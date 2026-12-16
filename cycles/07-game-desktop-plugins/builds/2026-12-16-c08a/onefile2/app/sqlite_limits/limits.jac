"""Limits kept in a SQLite file every process on the machine shares: one count per scope and actor, whoever counts.

Each use admitted is a row, which stands for `seconds` after it was made: a use is admitted
while fewer than `limit` rows of its scope and actor stand, as neojac's `memory_limits` admits
them. A use is counted inside one write that holds the file's lock, so two processes counting
the same actor at once are counted one after the other.
"""

import time;
import from common.contract { Host }
import from limits.contract { Limits }
import from shared_db.db { SharedDb, open_shared, shared_path }

glob LIMITS_SCHEMA: list[str] = [
    "CREATE TABLE IF NOT EXISTS limit_uses (scope TEXT NOT NULL, actor TEXT NOT NULL, at REAL NOT "
    "NULL, until REAL NOT NULL)",
    "CREATE INDEX IF NOT EXISTS limit_uses_of ON limit_uses (scope, actor, at)",
    "CREATE INDEX IF NOT EXISTS limit_uses_until ON limit_uses (until)",
];

obj SqliteLimits(Limits) {
    has path: str = "shared.db",
        busy_ms: int = 10000,
        sweep_every: int = 1024,
        db: SharedDb | None postinit,
        counted: int postinit;

    def postinit;

    def open(host: dyn Host);

    def kept -> SharedDb;

    def standing(scope: str, actor: str) -> int;

    def consume(scope: str, actor: str, limit: int, seconds: int) -> int;
}
