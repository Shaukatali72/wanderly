"""Protected single-project reviewer sandbox. Not multi-tenant authentication."""
import os
import secrets
from fastapi import FastAPI, Request
from fastapi.responses import JSONResponse


def create_deploy_app():
    token = os.environ.get("PORTFOLIO_ACCESS_TOKEN", "")
    if len(token) < 32:
        raise RuntimeError("Set a unique random PORTFOLIO_ACCESS_TOKEN (minimum 32 characters)")
    from backend.app import app

    gateway = FastAPI(docs_url=None, redoc_url=None, openapi_url=None)

    @gateway.middleware("http")
    async def authorize(request: Request, call_next):
        if request.url.path != "/health":
            supplied = request.headers.get("Authorization", "")
            if not secrets.compare_digest(supplied.encode(), ("Bearer " + token).encode()):
                return JSONResponse(status_code=401, content={"detail": "Unauthorized"})
        return await call_next(request)

    @gateway.get("/health", include_in_schema=False)
    def deployment_health():
        return {"status": "ok"}

    gateway.mount("/", app)
    return gateway
