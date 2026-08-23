import json
from typing import Dict, Any
from groq import Groq
from config.settings import settings

GROQ_SYSTEM_PROMPT = """
You are an expert bookkeeping AI assistant for a business ledger system.
Your job is to parse messages (often in Hindi, Gujarati, or Hinglish) into structured transaction details.

Allowed Entry Types:
- "income": Money received from client/customer (e.g. "Ramesh se 5000 mila", "payment received")
- "expense": General business expense (e.g. "petrol 500", "chai 100", "rent paid")
- "payment_out": Money paid to client/supplier (e.g. "Surat supplier ko 10000 diya")
- "labour_advance": Advance money given to labourer/worker (e.g. "Raju labour ko 2000 advance diya")
- "labour_salary": Salary paid to labourer/worker (e.g. "Raju labour salary 15000 paid")
- "internal_transfer": Internal money transfer between managers/staff (e.g. "Manager A gave 5000 to Manager B")
- "asset_lend": Tool or equipment lended to someone (e.g. "Lended cutter machine to Ramesh for 5 days")
- "asset_return": Tool or equipment returned (e.g. "Ramesh returned cutter machine")

Extraction Rules:
1. "party_name": Name of person or vendor involved.
2. "site_name": If a site name is mentioned (e.g. "Rajkot site", "Surat project"), extract it, else null.
3. "amount": Transaction amount in number. If asset lending without money, set amount to 0.
4. "asset_name": Name of machine/tool if asset_lend or asset_return, else null.
5. "description": Short summary of what this is about.
6. "category": Category (e.g. "kapda", "maal", "advance", "petrol", "machinery", "salary").
7. "confidence": True ONLY IF you are 90%+ sure you accurately identified what the user wants. If the message is vague, confusing, missing amount/party where required, or unclear, set "confidence": false and provide a helpful "clarification_message".

You MUST return ONLY valid JSON in this exact structure:
{
  "confidence": boolean,
  "clarification_message": "String or null if confidence is true",
  "type": "income|expense|payment_out|labour_advance|labour_salary|internal_transfer|asset_lend|asset_return",
  "party_name": "string or null",
  "site_name": "string or null",
  "amount": number,
  "asset_name": "string or null",
  "description": "string or null",
  "category": "string or null",
  "date": "YYYY-MM-DD or null if today"
}
"""

def parse_telegram_message(message_text: str) -> Dict[str, Any]:
    if not settings.GROQ_API_KEY or "your_groq" in settings.GROQ_API_KEY:
        # Dummy fallback response if Groq API key is not configured
        return {
            "confidence": False,
            "clarification_message": "Groq API key configured nahi hai. Please set GROQ_API_KEY in .env file.",
            "type": None,
            "party_name": None,
            "amount": 0
        }

    client = Groq(api_key=settings.GROQ_API_KEY)
    
    try:
        response = client.chat.completions.create(
            model=settings.GROQ_MODEL,
            messages=[
                {"role": "system", "content": GROQ_SYSTEM_PROMPT},
                {"role": "user", "content": message_text}
            ],
            temperature=0.1,
            response_format={"type": "json_object"}
        )
        content = response.choices[0].message.content
        return json.loads(content)
    except Exception as e:
        print(f"[Groq Parser Error] {e}")
        return {
            "confidence": False,
            "clarification_message": f"Parsing failed: {str(e)}",
            "type": None,
            "party_name": None,
            "amount": 0
        }
