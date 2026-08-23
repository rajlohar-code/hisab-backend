from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from middleware.logger_middleware import EndpointDateLoggerMiddleware
from api.entries import router as entries_router
from api.parties import router as parties_router
from api.assets import router as assets_router
from api.sites import router as sites_router
from api.reports import router as reports_router
from api.ai_query import router as ai_query_router
from api.telegram import router as telegram_router

app = FastAPI(
    title="Hisaab App API",
    description="Backend service for Hisaab App - Business Ledger with Groq AI, Supabase PostgreSQL, and Telegram Bot",
    version="1.0.0"
)

# 1. CORS Middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# 2. Custom Daily & Per-Endpoint Logger Middleware
app.add_middleware(EndpointDateLoggerMiddleware)

from api.labour import router as labour_router

# 3. Include Modular API Routers
app.include_router(entries_router)
app.include_router(parties_router)
app.include_router(labour_router)
app.include_router(assets_router)
app.include_router(sites_router)
app.include_router(reports_router)
app.include_router(ai_query_router)
app.include_router(telegram_router)

@app.on_event("startup")
def on_startup():
    from scripts.sync_db import sync_database_schema
    sync_database_schema()

@app.head("/{full_path:path}")
def head_catch_all(full_path: str):
    return {"status": "ok"}

@app.get("/")
def root():
    return {
        "status": "online",
        "app": "Hisaab Business Ledger API",
        "docs": "/docs",
        "redoc": "/redoc"
    }

if __name__ == "__main__":
    import uvicorn
    uvicorn.run("main:app", host="0.0.0.0", port=8000, reload=True)
