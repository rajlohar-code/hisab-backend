import httpx
from config.settings import settings

async def send_telegram_message(chat_id: int, text: str):
    if not settings.TELEGRAM_BOT_TOKEN or "your_telegram" in settings.TELEGRAM_BOT_TOKEN:
        print(f"[Telegram Mock Send] Chat ID: {chat_id} | Text: {text}")
        return False
        
    url = f"https://api.telegram.org/bot{settings.TELEGRAM_BOT_TOKEN}/sendMessage"
    payload = {
        "chat_id": chat_id,
        "text": text,
        "parse_mode": "Markdown"
    }
    
    async with httpx.AsyncClient() as client:
        try:
            res = await client.post(url, json=payload, timeout=10.0)
            return res.status_code == 200
        except Exception as e:
            print(f"[Telegram Send Error] {e}")
            return False
