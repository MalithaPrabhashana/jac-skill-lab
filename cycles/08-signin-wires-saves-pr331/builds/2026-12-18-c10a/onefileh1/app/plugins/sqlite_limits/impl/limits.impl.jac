impl SqliteLimits.postinit {
    self.db = None;
    self.data_dir = "";
    self.turn = threading.Lock();
}

impl SqliteLimits.open(host: dyn Host) {
    self.data_dir = host.data_dir();
    where = self.path if self.path != "" else os.path.join(self.data_dir, "shared.db");
    self.db = open_shared(where, LIMIT_TABLES);
}

impl SqliteLimits.consume(scope: str, actor: str, limit: int, seconds: int) -> int {
    with self.turn {
        write_begin(self.db);
        try {
            now = time.time();
            row = self.db.execute(
                "select began, used from limit_uses where scope = ? and actor = ?", (scope, actor)
            ).fetchone();
            began = now;
            used = 0;
            if row is not None and now - float(row[0]) < seconds {
                began = float(row[0]);
                used = int(row[1]);
            }
            delay = 0;
            if used >= limit {
                delay = min(self.longest_wait, int(seconds - (now - began)) + 1);
            } else {
                used += 1;
            }
            self.db.execute(
                "insert or replace into limit_uses (scope, actor, began, used) values (?, ?, ?, ?)",
                (scope, actor, began, used),
            );
            write_end(self.db);
            return delay;
        } except Exception as e {
            write_cancel(self.db);
            raise e;
        }
    }
}
