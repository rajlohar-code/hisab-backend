from fastapi import APIRouter, HTTPException, Query
from typing import Optional
from db.supabase import get_supabase

router = APIRouter(prefix="/reports", tags=["Reports"])

@router.get("/summary")
def get_financial_summary(site_name: Optional[str] = None):
    try:
        supabase = get_supabase()
        query = supabase.table("entries").select("*").eq("status", "approved")
        if site_name:
            query = query.ilike("site_name", f"%{site_name}%")
            
        res = query.execute()
        entries = res.data
        
        total_income = sum(float(e.get("amount", 0)) for e in entries if e.get("type") == "income")
        total_expense = sum(float(e.get("amount", 0)) for e in entries if e.get("type") == "expense")
        total_labour = sum(float(e.get("amount", 0)) for e in entries if e.get("type") in ["labour_advance", "labour_salary"])
        total_payments_out = sum(float(e.get("amount", 0)) for e in entries if e.get("type") == "payment_out")
        
        net_balance = total_income - (total_expense + total_labour + total_payments_out)
        
        return {
            "filter_site": site_name,
            "total_income": total_income,
            "total_expense": total_expense,
            "total_labour_cost": total_labour,
            "total_payments_out": total_payments_out,
            "net_balance": net_balance,
            "total_approved_entries": len(entries)
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.get("/pending-count")
def get_pending_count():
    try:
        supabase = get_supabase()
        res = supabase.table("entries").select("id", count="exact").eq("status", "pending").execute()
        return {"pending_count": res.count or len(res.data)}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.get("/top-parties")
def get_top_parties(limit: int = 5):
    try:
        supabase = get_supabase()
        res = supabase.table("entries").select("party_name, amount, type").eq("status", "approved").execute()
        
        party_totals = {}
        for e in res.data:
            party = e.get("party_name") or "Unknown"
            amt = float(e.get("amount", 0))
            party_totals[party] = party_totals.get(party, 0.0) + amt
            
        sorted_parties = sorted(party_totals.items(), key=lambda x: x[1], reverse=True)[:limit]
        return [{"party_name": k, "total_volume": v} for k, v in sorted_parties]
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
