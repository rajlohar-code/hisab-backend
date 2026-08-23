from pydantic import BaseModel, Field
from typing import Optional, Literal
from datetime import date as datetime_date, datetime

EntryType = Literal[
    "income",
    "expense",
    "payment_out",
    "labour_advance",
    "labour_salary",
    "internal_transfer",
    "asset_lend",
    "asset_return"
]

EntryStatus = Literal["pending", "approved", "rejected"]
EntrySource = Literal["telegram", "manual"]

class EntryBase(BaseModel):
    date: Optional[datetime_date] = Field(default_factory=datetime_date.today)
    type: EntryType
    party_name: Optional[str] = None
    site_name: Optional[str] = None
    amount: float = 0.0
    asset_name: Optional[str] = None
    description: Optional[str] = None
    category: Optional[str] = None
    status: EntryStatus = "pending"
    source: EntrySource = "manual"
    raw_message: Optional[str] = None

class EntryCreate(EntryBase):
    pass

class EntryUpdate(BaseModel):
    date: Optional[datetime_date] = None
    type: Optional[EntryType] = None
    party_name: Optional[str] = None
    site_name: Optional[str] = None
    amount: Optional[float] = None
    asset_name: Optional[str] = None
    description: Optional[str] = None
    category: Optional[str] = None
    status: Optional[EntryStatus] = None

class EntryResponse(EntryBase):
    id: str
    created_at: Optional[datetime] = None
    updated_at: Optional[datetime] = None

    class Config:
        from_attributes = True
