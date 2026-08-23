from fastapi import APIRouter, HTTPException, Query
from typing import List, Optional
from models.entry import EntryCreate, EntryUpdate, EntryResponse
from db.supabase import get_supabase

router = APIRouter(prefix="/entries", tags=["Entries"])

def _sync_asset_status_for_entry(entry_data: dict, supabase):
    try:
        e_type = entry_data.get("type")
        asset_name = entry_data.get("asset_name")
        party_name = entry_data.get("party_name")
        site_name = entry_data.get("site_name")
        
        if not asset_name:
            return
            
        if e_type == "asset_lend":
            supabase.table("assets").update({
                "status": "lended",
                "current_party_name": party_name,
                "current_site_name": site_name
            }).ilike("asset_name", asset_name).execute()
        elif e_type == "asset_return":
            supabase.table("assets").update({
                "status": "available",
                "current_party_name": None,
                "current_site_name": None
            }).ilike("asset_name", asset_name).execute()
    except Exception as err:
        print(f"[Asset Sync Error] {err}")

@router.get("", response_model=List[dict])
def list_entries(
    status: Optional[str] = Query(None, description="Filter by status: pending, approved, rejected"),
    type: Optional[str] = Query(None, description="Filter by entry type"),
    party_name: Optional[str] = Query(None, description="Filter by party name"),
    site_name: Optional[str] = Query(None, description="Filter by site name")
):
    try:
        supabase = get_supabase()
        query = supabase.table("entries").select("*")
        if status:
            query = query.eq("status", status)
        if type:
            query = query.eq("type", type)
        if party_name:
            query = query.ilike("party_name", f"%{party_name}%")
        if site_name:
            query = query.ilike("site_name", f"%{site_name}%")
            
        res = query.order("date", desc=True).execute()
        return res.data
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.get("/{entry_id}")
def get_entry(entry_id: str):
    try:
        supabase = get_supabase()
        res = supabase.table("entries").select("*").eq("id", entry_id).single().execute()
        if not res.data:
            raise HTTPException(status_code=404, detail="Entry not found")
        return res.data
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.post("", status_code=201)
def create_entry(payload: EntryCreate):
    try:
        supabase = get_supabase()
        data = payload.model_dump()
        if data.get("date"):
            data["date"] = str(data["date"])
        res = supabase.table("entries").insert(data).execute()
        created = res.data[0] if res.data else data
        _sync_asset_status_for_entry(created, supabase)
        return created
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.put("/{entry_id}")
def update_entry(entry_id: str, payload: EntryUpdate):
    try:
        supabase = get_supabase()
        data = payload.model_dump(exclude_unset=True)
        if data.get("date"):
            data["date"] = str(data["date"])
        res = supabase.table("entries").update(data).eq("id", entry_id).execute()
        if not res.data:
            raise HTTPException(status_code=404, detail="Entry not found or update failed")
        updated = res.data[0]
        _sync_asset_status_for_entry(updated, supabase)
        return updated
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.delete("/{entry_id}")
def delete_entry(entry_id: str):
    try:
        supabase = get_supabase()
        res = supabase.table("entries").delete().eq("id", entry_id).execute()
        return {"success": True, "message": f"Entry {entry_id} deleted successfully"}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.patch("/{entry_id}/approve")
def approve_entry(entry_id: str):
    try:
        supabase = get_supabase()
        res = supabase.table("entries").update({"status": "approved"}).eq("id", entry_id).execute()
        if not res.data:
            raise HTTPException(status_code=404, detail="Entry not found")
        updated = res.data[0]
        _sync_asset_status_for_entry(updated, supabase)
        return {"success": True, "message": "Entry approved", "data": updated}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.patch("/{entry_id}/reject")
def reject_entry(entry_id: str):
    try:
        supabase = get_supabase()
        res = supabase.table("entries").update({"status": "rejected"}).eq("id", entry_id).execute()
        if not res.data:
            raise HTTPException(status_code=404, detail="Entry not found")
        return {"success": True, "message": "Entry rejected", "data": res.data[0]}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
