"""The `limits` plugin that counts uses in the one SQLite file every instance of an app opens.

Each actor's uses in a scope are rows of that file, so the instances of an app on one machine share one count.
"""

import threading;
import time;
import from common.contract { Host }
import from limits.contract { Limits }
import from shared_db { open_shared, shared_path }

obj SqliteLimits(Limits) {
    has path: str = "";

    has db: any postinit,
        data_dir: str postinit,
        turn: any postinit,
        consumed: int postinit;

    def postinit;
    def open(host: dyn Host);
    def consume(scope: str, actor: str, limit: int, seconds: int) -> int;
}
