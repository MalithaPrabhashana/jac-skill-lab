"""Settings, read once from the environment."""

import os
from dataclasses import dataclass, field
from functools import lru_cache


def _env(name: str, default: str) -> str:
    value = os.environ.get(name)
    return value if value not in (None, "") else default


@dataclass(frozen=True)
class Settings:
    database_url: str = field(default_factory=lambda: _env("PRONET_DATABASE_URL", "sqlite:///./pronet.db"))
    jwt_secret: str = field(default_factory=lambda: _env("PRONET_JWT_SECRET", "dev-secret-change-me"))
    jwt_algorithm: str = "HS256"
    jwt_ttl_minutes: int = field(default_factory=lambda: int(_env("PRONET_JWT_TTL_MINUTES", "720")))
    ai_service_url: str = field(default_factory=lambda: _env("PRONET_AI_SERVICE_URL", "http://localhost:8002"))
    ai_timeout_seconds: float = field(default_factory=lambda: float(_env("PRONET_AI_TIMEOUT", "60")))
    # Shared with the AI service, which calls back into /internal for the search_people tool.
    internal_token: str = field(default_factory=lambda: _env("PRONET_INTERNAL_TOKEN", "internal-dev-token"))
    cors_origins: tuple[str, ...] = ("http://localhost:5173",)


@lru_cache
def get_settings() -> Settings:
    return Settings()
