from pydantic import BaseModel
from typing import Optional, Literal
from datetime import datetime

AssetStatus = Literal["available", "lended", "under_repair"]

class AssetBase(BaseModel):
    asset_name: str
    code_or_serial: Optional[str] = None
    current_party_name: Optional[str] = None
    current_site_name: Optional[str] = None
    status: AssetStatus = "available"
    notes: Optional[str] = None

class AssetCreate(AssetBase):
    pass

class AssetUpdate(BaseModel):
    asset_name: Optional[str] = None
    code_or_serial: Optional[str] = None
    current_party_name: Optional[str] = None
    current_site_name: Optional[str] = None
    status: Optional[AssetStatus] = None
    notes: Optional[str] = None

class AssetResponse(AssetBase):
    id: str
    created_at: Optional[datetime] = None
    updated_at: Optional[datetime] = None

    class Config:
        from_attributes = True
