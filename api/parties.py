from fastapi import APIRouter, HTTPException
from typing import List
from models.party import PartyCreate, PartyUpdate
from db.supabase import get_supabase

router = APIRouter(prefix="/parties", tags=["Parties"])

@router.get("")
def list_parties():
    try:
        supabase = get_supabase()
        res = supabase.table("parties").select("*").order("name").execute()
        return res.data
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.post("", status_code=201)
def create_party(payload: PartyCreate):
    try:
        supabase = get_supabase()
        data = payload.model_dump()
        res = supabase.table("parties").insert(data).execute()
        return res.data[0] if res.data else data
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.get("/{party_id}")
def get_party_with_ledger(party_id: str):
    try:
        supabase = get_supabase()
        party_res = supabase.table("parties").select("*").eq("id", party_id).single().execute()
        if not party_res.data:
            raise HTTPException(status_code=404, detail="Party not found")
        
        party_name = party_res.data.get("name")
        entries_res = supabase.table("entries").select("*").ilike("party_name", party_name).eq("status", "approved").order("date", desc=True).execute()
        
        total_in = sum(float(e.get("amount", 0)) for e in entries_res.data if e.get("type") in ["income", "payment_out"])
        total_out = sum(float(e.get("amount", 0)) for e in entries_res.data if e.get("type") in ["expense", "labour_advance", "labour_salary"])
        balance = total_in - total_out

        return {
            "party": party_res.data,
            "summary": {
                "total_in": total_in,
                "total_out": total_out,
                "net_balance": balance
            },
            "ledger_entries": entries_res.data
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.put("/{party_id}")
def update_party(party_id: str, payload: PartyUpdate):
    try:
        supabase = get_supabase()
        data = payload.model_dump(exclude_unset=True)
        res = supabase.table("parties").update(data).eq("id", party_id).execute()
        return res.data[0] if res.data else {"success": True}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.delete("/{party_id}")
def delete_party(party_id: str):
    try:
        supabase = get_supabase()
        supabase.table("parties").delete().eq("id", party_id).execute()
        return {"success": True, "message": f"Party {party_id} deleted successfully"}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
