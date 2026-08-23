from pydantic import BaseModel
from typing import Optional, Literal
from datetime import datetime

PartyType = Literal["customer", "supplier", "labour", "manager", "partner", "both", "other"]
SalaryType = Literal["daily", "monthly"]

class PartyBase(BaseModel):
    name: str
    type: Optional[PartyType] = "customer"
    phone: Optional[str] = None
    notes: Optional[str] = None
    salary_type: Optional[SalaryType] = None
    daily_rate: Optional[float] = 0.0
    monthly_rate: Optional[float] = 0.0
    supplies_item: Optional[str] = None

class PartyCreate(PartyBase):
    pass

class PartyUpdate(BaseModel):
    name: Optional[str] = None
    type: Optional[PartyType] = None
    phone: Optional[str] = None
    notes: Optional[str] = None
    salary_type: Optional[SalaryType] = None
    daily_rate: Optional[float] = None
    monthly_rate: Optional[float] = None
    supplies_item: Optional[str] = None

class PartyResponse(PartyBase):
    id: str
    created_at: Optional[datetime] = None
    updated_at: Optional[datetime] = None

    class Config:
        from_attributes = True
