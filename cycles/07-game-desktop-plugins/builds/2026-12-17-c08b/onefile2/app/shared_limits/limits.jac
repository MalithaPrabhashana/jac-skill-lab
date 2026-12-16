"""`limits` counted in a SQLite file every process on the machine opens: one count per scope and actor for all of them."""

import time;
import from common.contract { Host }
import from limits.contract { Limits }
import from sqlshare { Shared, first_of, kept_at, open_shared, run }

glob PART: str = "shared_limits";

glob LAYOUT: int = 1;

glob TABLES: list[str] = [
    "create table sl_uses (scope text not null, actor text not null, at real not null, until real "
    "not null)",
    "create index sl_uses_by_key on sl_uses (scope, actor, at)",
    "create index sl_uses_by_until on sl_uses (until)",
];

obj SharedLimits(Limits) {
    has path: str = "",
        busy_ms: int = 30000,
        sweep_every: int = 1024;

    has kept: Shared | None postinit,
        calls: int postinit;

    def postinit;
    def open(host: dyn Host);
    def file -> Shared;
    def consume(scope: str, actor: str, limit: int, seconds: int) -> int;
    def sweep -> int;
    def held -> int;
}
