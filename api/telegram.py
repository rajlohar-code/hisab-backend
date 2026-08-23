from fastapi import APIRouter, Request, HTTPException
from config.settings import settings
from services.groq_parser import parse_telegram_message
from services.telegram_bot import send_telegram_message
from db.supabase import get_supabase

router = APIRouter(prefix="/webhook", tags=["Telegram Webhook"])

@router.post("/telegram")
async def telegram_webhook(request: Request):
    try:
        body = await request.json()
        message = body.get("message")
        if not message:
            return {"status": "ignored", "reason": "No message object"}
            
        chat_id = message.get("chat", {}).get("id")
        text = message.get("text")
        
        if not text or not chat_id:
            return {"status": "ignored", "reason": "No text or chat_id"}
            
        # Security check: Match ALLOWED_CHAT_ID if configured
        allowed_chat = str(settings.TELEGRAM_ALLOWED_CHAT_ID).strip()
        if allowed_chat and allowed_chat != "your_group_chat_id" and str(chat_id) != allowed_chat:
            print(f"[Security Warning] Unauthorized chat ID: {chat_id}")
            return {"status": "forbidden", "reason": "Chat ID not authorized"}

        # Groq AI parsing
        parsed = parse_telegram_message(text)
        
        # Check Confidence
        if not parsed.get("confidence", False):
            clarification = parsed.get("clarification_message") or "❌ Message samajh nahi aaya. Please thoda clear details (amount, party, type) ke saath likhein."
            await send_telegram_message(chat_id, clarification)
            return {
                "status": "clarification_requested",
                "message": clarification
            }

        # Confident parsing -> Save to Supabase as PENDING entry
        entry_data = {
            "type": parsed.get("type") or "expense",
            "party_name": parsed.get("party_name"),
            "site_name": parsed.get("site_name"),
            "amount": parsed.get("amount", 0.0),
            "asset_name": parsed.get("asset_name"),
            "description": parsed.get("description"),
            "category": parsed.get("category"),
            "status": "pending",
            "source": "telegram",
            "raw_message": text
        }
        
        try:
            supabase = get_supabase()
            insert_res = supabase.table("entries").insert(entry_data).execute()
            created_entry = insert_res.data[0] if insert_res.data else entry_data
        except Exception as db_err:
            print(f"[Database Save Error] {db_err}")
            created_entry = entry_data

        # Reply on Telegram
        reply_msg = (
            f"✅ *Entry saved as PENDING!*\n\n"
            f"📌 *Type:* `{entry_data['type']}`\n"
            f"👤 *Party:* `{entry_data.get('party_name') or 'N/A'}`\n"
            f"🏗️ *Site:* `{entry_data.get('site_name') or 'General'}`\n"
            f"💵 *Amount:* `₹{entry_data['amount']}`\n"
            f"📝 *Details:* `{entry_data.get('description') or 'N/A'}`\n\n"
            f"_Please review & approve in Hisaab Mobile App._"
        )
        await send_telegram_message(chat_id, reply_msg)
        
        return {
            "status": "success",
            "entry": created_entry
        }
        
    except Exception as e:
        print(f"[Telegram Webhook Error] {e}")
        raise HTTPException(status_code=500, detail=str(e))
