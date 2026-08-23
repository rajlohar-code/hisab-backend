import sys
from supabase import create_client, Client
from config.settings import settings

_supabase_client: Client = None

def get_supabase() -> Client:
    global _supabase_client
    if _supabase_client is None:
        if not settings.SUPABASE_URL or "your-project-id" in settings.SUPABASE_URL:
            # Fallback warning if not configured
            print("[Warning] Supabase URL is placeholder. Please configure your .env file.", file=sys.stderr)
        try:
            _supabase_client = create_client(settings.SUPABASE_URL, settings.SUPABASE_KEY)
        except Exception as e:
            print(f"[Supabase Init Error] {e}", file=sys.stderr)
            raise e
    return _supabase_client
