from fastapi import APIRouter, HTTPException
from pydantic import BaseModel
from typing import Optional, List
from datetime import date, datetime
from db.supabase import get_supabase

router = APIRouter(prefix="/api/labour", tags=["Labour Management"])

class LabourCreate(BaseModel):
    name: str
    phone: Optional[str] = None
    rate_type: str = "daily" # 'daily' | 'monthly'
    daily_rate: float = 0.0
    monthly_rate: float = 0.0
    status: str = "active" # 'active' | 'gaon' | 'inactive'
    notes: Optional[str] = None

class LabourUpdate(BaseModel):
    name: Optional[str] = None
    phone: Optional[str] = None
    rate_type: Optional[str] = None
    daily_rate: Optional[float] = None
    monthly_rate: Optional[float] = None
    status: Optional[str] = None
    notes: Optional[str] = None

class AttendanceMark(BaseModel):
    labour_id: str
    date: str # YYYY-MM-DD
    status: str # 'present' (1.0) | 'half_day' (0.5) | 'absent' (0.0) | 'overtime'
    hours_ot: Optional[float] = 0.0
    site_name: Optional[str] = None
    notes: Optional[str] = None

class SettleHisaab(BaseModel):
    labour_id: str
    amount_paid: float
    site_name: Optional[str] = None
    notes: Optional[str] = None

@router.get("")
def get_labourers(status: Optional[str] = None):
    try:
        supabase = get_supabase()
        query = supabase.table("labourers").select("*")
        if status and status.upper() != "ALL":
            query = query.eq("status", status.lower())
        res = query.order("name").execute()
        return {"success": True, "data": res.data or []}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.post("")
def create_labourer(labour: LabourCreate):
    try:
        supabase = get_supabase()
        data = labour.model_dump()
        res = supabase.table("labourers").insert(data).execute()
        return {"success": True, "data": res.data[0] if res.data else {}}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.put("/{labour_id}")
def update_labourer(labour_id: str, labour: LabourUpdate):
    try:
        supabase = get_supabase()
        data = {k: v for k, v in labour.model_dump().items() if v is not None}
        res = supabase.table("labourers").update(data).eq("id", labour_id).execute()
        return {"success": True, "data": res.data[0] if res.data else {}}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.delete("/{labour_id}")
def delete_labourer(labour_id: str):
    try:
        supabase = get_supabase()
        res = supabase.table("labourers").delete().eq("id", labour_id).execute()
        return {"success": True, "message": "Labourer deleted"}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

# Attendance Endpoints
@router.get("/attendance")
def get_attendance(date_str: Optional[str] = None):
    try:
        supabase = get_supabase()
        target_date = date_str or date.today().isoformat()
        res = supabase.table("attendance").select("*").eq("date", target_date).execute()
        return {"success": True, "date": target_date, "data": res.data or []}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.post("/attendance")
def mark_attendance(att: AttendanceMark):
    try:
        supabase = get_supabase()
        data = att.model_dump()
        res = supabase.table("attendance").upsert(data, on_conflict="labour_id,date").execute()
        return {"success": True, "data": res.data[0] if res.data else {}}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

# Summary & Upaad Hisaab Calculation
@router.get("/{labour_id}/summary")
def get_labour_summary(labour_id: str):
    try:
        supabase = get_supabase()
        # 1. Fetch Labourer Info
        l_res = supabase.table("labourers").select("*").eq("id", labour_id).execute()
        if not l_res.data:
            raise HTTPException(status_code=404, detail="Labourer not found")
        labourer = l_res.data[0]

        # 2. Fetch Attendance
        att_res = supabase.table("attendance").select("*").eq("labour_id", labour_id).execute()
        attendances = att_res.data or []

        total_present_days = 0.0
        for a in attendances:
            st = a.get("status", "present")
            if st == "present":
                total_present_days += 1.0
            elif st == "half_day":
                total_present_days += 0.5
            elif st == "overtime":
                total_present_days += 1.0 + (a.get("hours_ot", 0.0) / 8.0)

        daily_rate = float(labourer.get("daily_rate") or 0.0)
        total_earned = total_present_days * daily_rate

        # 3. Fetch Upaad/Payments (entries from ledger for this Labourer)
        labour_name = labourer.get("name")
        e_res = supabase.table("entries").select("*").eq("party_name", labour_name).execute()
        entries = e_res.data or []

        total_paid_upaad = 0.0

        for e in entries:
            t = e.get("type")
            st = e.get("status")
            if st == "approved":
                if t in ("labour_payout", "labour_advance", "labour_salary"):
                    total_paid_upaad += float(e.get("amount") or 0.0)

        net_balance = total_earned - total_paid_upaad

        return {
            "success": True,
            "labourer": labourer,
            "summary": {
                "total_present_days": total_present_days,
                "daily_rate": daily_rate,
                "total_earned": total_earned,
                "total_paid_upaad": total_paid_upaad,
                "net_payable": net_balance
            }
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
