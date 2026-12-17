"""The `limits` abstraction with counts kept in one SQLite file that every process on the machine shares.

Uses are counted in fixed windows: each scope and actor may use a limit's worth of calls in each window of seconds. The count is kept in the shared file, so an instance that counts a use is seen by every other instance that counts one.
"""

import os;
import threading;
import time;
import from common.contract { Host }
import from limits.contract { Limits }
import from sqlshare.db { open_shared, write_begin, write_end, write_cancel }

glob LIMIT_TABLES: list[str] = [
    "create table if not exists limit_uses (scope text not null, actor text not null, began real "
    "not null, used integer not null, primary key (scope, actor))",
];

obj SqliteLimits(Limits) {
    has path: str = "",
        longest_wait: int = 3600;

    has db: any postinit,
        data_dir: str postinit,
        turn: any postinit;

    def postinit;

    def open(host: dyn Host);

    def consume(scope: str, actor: str, limit: int, seconds: int) -> int;
}
