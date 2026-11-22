"""FastAPI app: routes, error mapping, CORS and migrations on startup."""

import logging
from contextlib import asynccontextmanager

from fastapi import FastAPI, Request
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse

from app.api import routes_ai, routes_auth, routes_internal, routes_paths, routes_topics
from app.config import get_settings
from app.db import engine
from app.services.errors import ServiceError
from migrations.runner import migrate

logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(name)s %(message)s")


@asynccontextmanager
async def lifespan(_app: FastAPI):
    migrate(engine)
    yield


def create_app() -> FastAPI:
    app = FastAPI(title="Skillpath API", version="2.1.0", lifespan=lifespan)
    app.add_middleware(
        CORSMiddleware,
        allow_origins=list(get_settings().cors_origins),
        allow_methods=["*"],
        allow_headers=["*"],
    )

    @app.exception_handler(ServiceError)
    async def _service_error(_req: Request, exc: ServiceError) -> JSONResponse:
        return JSONResponse({"detail": exc.message}, status_code=exc.status_code)

    for module in (routes_auth, routes_topics, routes_paths, routes_ai, routes_internal):
        app.include_router(module.router)

    @app.get("/healthz")
    def healthz() -> dict:
        return {"ok": True}

    return app


app = create_app()
