impl SqliteLimits.postinit {
    self.db = None;
    self.data_dir = "";
    self.turn = threading.Lock();
    self.consumed = 0;
}

impl SqliteLimits.open(host: dyn Host) {
    self.data_dir = host.data_dir();
    self.db = open_shared(shared_path(self.path, self.data_dir));
}

impl SqliteLimits.consume(scope: str, actor: str, limit: int, seconds: int) -> int {
    now = time.time();
    with self.turn {
        self.db.execute("begin immediate");
        try {
            self.consumed += 1;
            if self.consumed % 1024 == 0 {
                self.db.execute("delete from limit_uses where used + seconds <= ?", (now,));
            }
            self.db.execute(
                "delete from limit_uses where scope = ? and actor = ? and used <= ?",
                (scope, actor, now - seconds),
            );
            uses = [
                r[0]
                for r in self.db.execute(
                    "select used from limit_uses where scope = ? and actor = ? order by used",
                    (scope, actor),
                )
            ];
            if len(uses) >= limit {
                oldest = uses[0] if len(uses) > 0 else now;
                retry_in = int(seconds - (now - oldest)) + 1;
                self.db.execute("commit");
                return retry_in;
            }
            self.db.execute(
                "insert into limit_uses (scope, actor, used, seconds) values (?, ?, ?, ?)",
                (scope, actor, now, seconds),
            );
            self.db.execute("commit");
            return 0;
        } except Exception as e {
            self.db.execute("rollback");
            raise e;
        }
    }
}
