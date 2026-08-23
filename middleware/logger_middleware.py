import os
import time
import json
from datetime import datetime
from starlette.middleware.base import BaseHTTPMiddleware
from starlette.requests import Request
from starlette.responses import Response

def get_endpoint_action_name(method: str, path: str) -> str:
    """
    Derives granular, dedicated log file name per endpoint action:
    e.g.:
      POST /parties -> create_party
      PUT /parties/{id} -> update_party
      DELETE /parties/{id} -> delete_party
      GET /parties -> get_parties
      GET /parties/{id} -> get_party_ledger
      POST /entries -> create_entry
      PUT /entries/{id} -> update_entry
      DELETE /entries/{id} -> delete_entry
      PATCH /entries/{id}/approve -> approve_entry
      PATCH /entries/{id}/reject -> reject_entry
      GET /bootstrap -> get_bootstrap
    """
    method = method.upper()
    parts = [p for p in path.strip("/").split("/") if p]
    
    if not parts:
        return "root"
    
    # 1. Custom single endpoints
    if parts[0] == "bootstrap":
        return "get_bootstrap"
    if parts[0] == "reports" and len(parts) > 1:
        return f"get_{parts[1]}_report"
    if parts[0] == "ai" and len(parts) > 1:
        return f"ai_{parts[1]}"
    if parts[0] == "webhook" and len(parts) > 1:
        return f"telegram_{parts[1]}"
    
    # 2. Entity endpoints (parties, entries, sites, assets)
    raw_entity = parts[0]
    entity = raw_entity.rstrip("s")
    if entity == "partie":
        entity = "party"
    
    # Check for sub-actions like /entries/{id}/approve
    if len(parts) >= 3:
        sub_action = parts[2]
        return f"{sub_action}_{entity}"
    
    # Single item by ID (2 parts: e.g. /parties/{id} or /entries/{id})
    if len(parts) == 2:
        if method == "GET":
            if entity == "party":
                return "get_party_ledger"
            return f"get_{entity}_detail"
        elif method == "PUT":
            return f"update_{entity}"
        elif method == "DELETE":
            return f"delete_{entity}"
        elif method == "PATCH":
            return f"patch_{entity}"
    
    # Collection level (1 part: e.g. /parties, /entries, /sites, /assets)
    if len(parts) == 1:
        if method == "GET":
            return f"get_{raw_entity}"  # get_parties, get_entries, get_sites, get_assets
        elif method == "POST":
            return f"create_{entity}"  # create_party, create_entry, create_site, create_asset
    
    action = method.lower()
    return f"{action}_{'_'.join(parts)}"


class EndpointDateLoggerMiddleware(BaseHTTPMiddleware):
    async def dispatch(self, request: Request, call_next):
        start_time = time.time()
        
        # 1. Determine date folder: logs/YYYY-MM-DD/
        date_str = datetime.now().strftime("%Y-%m-%d")
        logs_dir = os.path.join("logs", date_str)
        os.makedirs(logs_dir, exist_ok=True)
        
        # 2. Determine granular endpoint action slug
        path = request.url.path
        action_slug = get_endpoint_action_name(request.method, path)
        log_file_path = os.path.join(logs_dir, f"{action_slug}.log")
        
        # 3. Read request body safely
        request_body_bytes = await request.body()
        async def receive():
            return {"type": "http.request", "body": request_body_bytes}
        request = Request(request.scope, receive=receive)
        
        try:
            request_payload = json.loads(request_body_bytes.decode("utf-8")) if request_body_bytes else None
        except Exception:
            request_payload = request_body_bytes.decode("utf-8", errors="ignore") if request_body_bytes else None

        # Clean headers
        headers_dict = dict(request.headers)
        if "authorization" in headers_dict:
            headers_dict["authorization"] = "***REDACTED***"
            
        error_details = None
        status_code = 500
        response_body = None
        
        try:
            response = await call_next(request)
            status_code = response.status_code
            
            # Read response body for logging
            response_body_bytes = b""
            async for chunk in response.body_iterator:
                response_body_bytes += chunk
            
            # Reconstruct response so standard FastAPI flow continues
            response = Response(
                content=response_body_bytes,
                status_code=response.status_code,
                headers=dict(response.headers),
                media_type=response.media_type
            )
            
            try:
                response_body = json.loads(response_body_bytes.decode("utf-8"))
            except Exception:
                response_body = response_body_bytes.decode("utf-8", errors="ignore")
                
        except Exception as exc:
            error_details = str(exc)
            status_code = 500
            raise exc
        finally:
            end_time = time.time()
            duration_ms = round((end_time - start_time) * 1000, 2)
            
            log_entry = {
                "timestamp": datetime.now().isoformat(),
                "method": request.method,
                "url": str(request.url),
                "path": request.url.path,
                "endpoint_action": action_slug,
                "client_ip": request.client.host if request.client else None,
                "headers": headers_dict,
                "request_payload": request_payload,
                "status_code": status_code,
                "response_time_ms": duration_ms,
                "response_payload": response_body,
                "error_details": error_details
            }
            
            try:
                with open(log_file_path, "a", encoding="utf-8") as f:
                    f.write(json.dumps(log_entry, ensure_ascii=False, indent=2) + "\n---\n")
            except Exception as log_err:
                print(f"[Logging Middleware Error] Failed to write log: {log_err}")
                
        return response
