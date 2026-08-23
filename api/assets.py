from fastapi import APIRouter, HTTPException
from typing import Optional
from models.asset import AssetCreate, AssetUpdate
from db.supabase import get_supabase

router = APIRouter(prefix="/assets", tags=["Assets"])

@router.get("")
def list_assets(status: Optional[str] = None):
    try:
        supabase = get_supabase()
        query = supabase.table("assets").select("*")
        if status:
            query = query.eq("status", status)
        res = query.order("asset_name").execute()
        return res.data
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.post("", status_code=201)
def create_asset(payload: AssetCreate):
    try:
        supabase = get_supabase()
        data = payload.model_dump()
        res = supabase.table("assets").insert(data).execute()
        return res.data[0] if res.data else data
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.put("/{asset_id}")
def update_asset(asset_id: str, payload: AssetUpdate):
    try:
        supabase = get_supabase()
        data = payload.model_dump(exclude_unset=True)
        res = supabase.table("assets").update(data).eq("id", asset_id).execute()
        return res.data[0] if res.data else {"success": True}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.delete("/{asset_id}")
def delete_asset(asset_id: str):
    try:
        supabase = get_supabase()
        supabase.table("assets").delete().eq("id", asset_id).execute()
        return {"success": True, "message": f"Asset {asset_id} deleted successfully"}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
