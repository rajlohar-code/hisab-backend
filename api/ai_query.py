from fastapi import APIRouter, HTTPException
from pydantic import BaseModel
from services.nlp_sql import execute_nlp_query

router = APIRouter(prefix="/ai", tags=["AI Query"])

class AIQueryRequest(BaseModel):
    question: str

@router.post("/query")
def ask_ai_question(payload: AIQueryRequest):
    if not payload.question.strip():
        raise HTTPException(status_code=400, detail="Question cannot be empty.")
        
    result = execute_nlp_query(payload.question)
    return result
