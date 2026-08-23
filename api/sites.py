from fastapi import APIRouter, HTTPException
from typing import Optional
from models.site import SiteCreate, SiteUpdate
from db.supabase import get_supabase

router = APIRouter(prefix="/sites", tags=["Sites"])

@router.get("")
def list_sites(status: Optional[str] = None):
    try:
        supabase = get_supabase()
        query = supabase.table("sites").select("*")
        if status:
            query = query.eq("status", status)
        res = query.order("name").execute()
        return res.data
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.post("", status_code=201)
def create_site(payload: SiteCreate):
    try:
        supabase = get_supabase()
        data = payload.model_dump()
        res = supabase.table("sites").insert(data).execute()
        return res.data[0] if res.data else data
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.get("/{site_id}")
def get_site_details(site_id: str):
    try:
        supabase = get_supabase()
        site_res = supabase.table("sites").select("*").eq("id", site_id).single().execute()
        if not site_res.data:
            raise HTTPException(status_code=404, detail="Site not found")
        
        site_name = site_res.data.get("name")
        entries_res = supabase.table("entries").select("*").ilike("site_name", site_name).execute()
        
        total_income = sum(float(e.get("amount", 0)) for e in entries_res.data if e.get("type") == "income")
        total_expense = sum(float(e.get("amount", 0)) for e in entries_res.data if e.get("type") in ["expense", "labour_advance", "labour_salary"])
        
        return {
            "site": site_res.data,
            "financial_summary": {
                "total_income": total_income,
                "total_expense": total_expense,
                "net_margin": total_income - total_expense
            },
            "entries": entries_res.data
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.put("/{site_id}")
def update_site(site_id: str, payload: SiteUpdate):
    try:
        supabase = get_supabase()
        data = payload.model_dump(exclude_unset=True)
        res = supabase.table("sites").update(data).eq("id", site_id).execute()
        return res.data[0] if res.data else {"success": True}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.delete("/{site_id}")
def delete_site(site_id: str):
    try:
        supabase = get_supabase()
        supabase.table("sites").delete().eq("id", site_id).execute()
        return {"success": True, "message": f"Site {site_id} deleted successfully"}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
