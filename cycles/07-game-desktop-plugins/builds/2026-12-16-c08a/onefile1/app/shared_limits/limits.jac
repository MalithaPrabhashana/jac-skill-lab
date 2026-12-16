"""`limits` counted in a SQLite file that every process of the app on one machine shares: each use within the window."""

import time;
import from common.contract { Host }
import from limits.contract { Limits }
import from shared_sqlite.db { SharedDb, open_shared }

obj SharedLimits(Limits) {
    has path: str = "shared.db",
        busy_seconds: float = 10.0,
        sweep_every: int = 1000;

    has db: SharedDb | None postinit,
        since_sweep: int postinit;

    def postinit;

    def open(host: dyn Host);

    def kept -> SharedDb;

    def consume(scope: str, actor: str, limit: int, seconds: int) -> int;

    def held -> int;
}
