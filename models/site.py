from pydantic import BaseModel
from typing import Optional, Literal
from datetime import datetime

SiteStatus = Literal["active", "completed", "on_hold"]

class SiteBase(BaseModel):
    name: str
    location: Optional[str] = None
    status: SiteStatus = "active"
    notes: Optional[str] = None

class SiteCreate(SiteBase):
    pass

class SiteUpdate(BaseModel):
    name: Optional[str] = None
    location: Optional[str] = None
    status: Optional[SiteStatus] = None
    notes: Optional[str] = None

class SiteResponse(SiteBase):
    id: str
    created_at: Optional[datetime] = None
    updated_at: Optional[datetime] = None

    class Config:
        from_attributes = True
