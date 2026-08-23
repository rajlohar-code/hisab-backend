from pydantic import BaseModel, Field
from typing import Optional, Dict, Any

class TelegramChat(BaseModel):
    id: int
    type: Optional[str] = None
    title: Optional[str] = None

class TelegramUser(BaseModel):
    id: int
    first_name: Optional[str] = None
    username: Optional[str] = None

class TelegramMessage(BaseModel):
    message_id: int
    from_user: Optional[TelegramUser] = Field(default=None, alias="from")
    chat: TelegramChat
    text: Optional[str] = None
    date: int

    class Config:
        populate_by_name = True

class TelegramWebhookPayload(BaseModel):
    update_id: int
    message: Optional[TelegramMessage] = None

class GroqParseResult(BaseModel):
    confidence: bool
    clarification_message: Optional[str] = None
    type: Optional[str] = None
    party_name: Optional[str] = None
    site_name: Optional[str] = None
    amount: float = 0.0
    asset_name: Optional[str] = None
    description: Optional[str] = None
    category: Optional[str] = None
    date: Optional[str] = None
