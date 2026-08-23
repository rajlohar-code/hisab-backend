import json
import re
from typing import Dict, Any
from groq import Groq
from config.settings import settings
from db.supabase import get_supabase

AI_BUSINESS_ASSISTANT_PROMPT = """
You are a PostgreSQL SQL database expert for a business ledger application.
Given a user's question in natural language (Hindi, English, Hinglish), generate a SAFE read-only SQL query (`SELECT` ONLY).

Database Schema Context:
1. `entries`: Daily financial & business ledger transactions (income, expense, labour_payout, internal_transfer, asset_lend, asset_return).
   - `type`: 'income', 'expense', 'labour_payout' (also includes legacy 'labour_advance' & 'labour_salary'), 'payment_out', 'internal_transfer'.
   - `labour_payout`: Represents any advance, upaad, or salary payment given to a labourer.
2. `labourers`: Karigar / Labour Directory (`name`, `daily_rate`, `status` ['active', 'gaon']).
3. `attendance`: Daily attendance log for labourers (`status` ['present' (1.0), 'half_day' (0.5), 'absent' (0.0)]).
4. `parties`: Directory of customers, suppliers, and business partners.
5. `sites`: Active construction & work project sites.
6. `assets`: Machinery, tools, and equipment status.

CRITICAL RULES FOR YOUR RESPONSE:
1. Answer the user's question accurately using the live database records provided.
2. When asked about advance, upaad, or salary paid to a labourer, sum all `labour_payout`, `labour_advance`, and `labour_salary` entries for that party.
3. Speak in natural, friendly Hinglish or English (e.g. "Raju ko ab tak total ₹5,000 ka upaad / payment diya gaya hai...").
4. NEVER output internal database UUIDs.
5. NEVER mention raw SQL syntax or technical column names.
"""

def execute_nlp_query(user_question: str) -> Dict[str, Any]:
    if not settings.GROQ_API_KEY or "your_groq" in settings.GROQ_API_KEY:
        return {
            "success": False,
            "answer": "Groq API Key set nahi hai. .env file setup karo."
        }

    # 1. Fetch real live records from Supabase tables
    raw_data: Dict[str, Any] = {}
    try:
        supabase = get_supabase()
        entries_data = supabase.table("entries").select("*").execute().data or []
        parties_data = supabase.table("parties").select("*").execute().data or []
        sites_data = supabase.table("sites").select("*").execute().data or []
        assets_data = supabase.table("assets").select("*").execute().data or []
        labourers_data = supabase.table("labourers").select("*").execute().data or []
        attendance_data = supabase.table("attendance").select("*").execute().data or []

        raw_data = {
            "total_entries_count": len(entries_data),
            "entries": entries_data,
            "parties": parties_data,
            "sites": sites_data,
            "assets": assets_data,
            "labourers": labourers_data,
            "attendance": attendance_data
        }
    except Exception as db_err:
        print(f"[Supabase Fetch Error] {db_err}")
        return {"success": False, "answer": f"Database fetch error: {str(db_err)}"}

    # 2. Call Groq AI LLM with full context
    try:
        client = Groq(api_key=settings.GROQ_API_KEY)
        
        prompt_content = f"""
User Question: "{user_question}"

LIVE DATABASE RECORDS CONTEXT:
{json.dumps(raw_data, indent=2)}

Please answer the user question accurately based on the above live data.
"""

        response = client.chat.completions.create(
            model=settings.GROQ_MODEL,
            messages=[
                {"role": "system", "content": AI_BUSINESS_ASSISTANT_PROMPT},
                {"role": "user", "content": prompt_content}
            ],
            temperature=0.2,
            max_tokens=1024
        )

        answer_text = response.choices[0].message.content or ""
        # Clean out any thinking tags if present
        answer_text = re.sub(r'<think>.*?</think>', '', answer_text, flags=re.DOTALL).strip()

        return {
            "success": True,
            "question": user_question,
            "answer": answer_text,
            "data": raw_data
        }

    except Exception as e:
        print(f"[Groq AI Error] {e}")
        return {"success": False, "answer": f"AI service error: {str(e)}"}
