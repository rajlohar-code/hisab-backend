import os
import sys

# Ensure project root is in python path
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

import httpx
from config.settings import settings

def sync_database_schema():
    print("--------------------------------------------------")
    print("🔄 [DB Auto-Sync] Checking and applying schema.sql...")
    print("--------------------------------------------------")
    
    schema_file = "schema.sql"
    if not os.path.exists(schema_file):
        print(f"❌ [DB Auto-Sync] Schema file '{schema_file}' not found.")
        return False

    with open(schema_file, "r", encoding="utf-8") as f:
        sql_content = f.read()

    supabase_url = settings.SUPABASE_URL.rstrip("/")
    supabase_key = settings.SUPABASE_KEY
    
    if not supabase_url or "your-project-id" in supabase_url:
        print("⚠️ [DB Auto-Sync] SUPABASE_URL is placeholder. Skipping auto-sync. Please update .env file.")
        return True

    # 1. Attempt RPC call to exec_sql or postgrest rest
    rpc_endpoint = f"{supabase_url}/rest/v1/rpc/exec_sql"
    headers = {
        "apikey": supabase_key,
        "Authorization": f"Bearer {supabase_key}",
        "Content-Type": "application/json"
    }
    
    try:
        with httpx.Client(timeout=15.0) as client:
            resp = client.post(rpc_endpoint, json={"sql_query": sql_content}, headers=headers)
            if resp.status_code in [200, 201, 204]:
                print("✅ [DB Auto-Sync] Schema successfully synced with Supabase!")
                return True
            else:
                print(f"ℹ️ [DB Auto-Sync] REST RPC status ({resp.status_code}): {resp.text}")
                print("💡 Note: Direct SQL execution requires Supabase SQL Editor execution or Postgres connection string.")
                return True
    except Exception as e:
        print(f"⚠️ [DB Auto-Sync Warning] Sync check finished with note: {e}")
        return True

if __name__ == "__main__":
    sync_database_schema()
