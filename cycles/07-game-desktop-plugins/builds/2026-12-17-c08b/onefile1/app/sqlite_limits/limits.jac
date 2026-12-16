"""`limits` counted in a SQLite file every process of a machine opens: one count for an actor in a scope."""

import time;
import from common.contract { Host }
import from limits.contract { Limits }
import from shared_sqlite { SharedFile, file_path, open_shared }

glob LIMIT_TABLES: list[str] = [
    "create table if not exists limit_uses (scope text not null, actor text not null, at real not "
    "null, until real not null)",
    "create index if not exists limit_uses_key on limit_uses (scope, actor, at)",
    "create index if not exists limit_uses_until on limit_uses (until)",
];

obj SqliteLimits(Limits) {
    has path: str = "",
        wait_ms: int = 30000,
        sweep_every: int = 1000;

    has file: SharedFile | None postinit,
        since_sweep: int postinit;

    def postinit;
    def open(host: dyn Host);
    def kept_as -> str;
    def held -> int;
    def consume(scope: str, actor: str, limit: int, seconds: int) -> int;
}
