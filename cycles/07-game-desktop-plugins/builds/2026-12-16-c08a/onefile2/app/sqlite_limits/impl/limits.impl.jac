impl SqliteLimits.postinit {
    self.db = None;
    self.counted = 0;
}

impl SqliteLimits.open(host: dyn Host) {
    self.db = open_shared(shared_path(self.path, host.data_dir()), LIMITS_SCHEMA, self.busy_ms);
}

impl SqliteLimits.kept -> SharedDb {
    db = self.db;
    if db is None {
        raise RuntimeError("sqlite_limits was asked to count before it was opened");
    }
    return db;
}

impl SqliteLimits.standing(scope: str, actor: str) -> int {
    now = time.time();
    return self.kept().rows(
        "SELECT count(*) FROM limit_uses WHERE scope = ? AND actor = ? AND until > ?",
        [scope, actor, now],
    )[0][0];
}

impl SqliteLimits.consume(scope: str, actor: str, limit: int, seconds: int) -> int {
    now = time.time();
    delay = 0;
    with self.kept().writing() as c {
        c.execute(
            "DELETE FROM limit_uses WHERE scope = ? AND actor = ? AND at <= ?",
            [scope, actor, now - seconds],
        );
        row = c.execute(
            "SELECT count(*), min(at) FROM limit_uses WHERE scope = ? AND actor = ?", [scope, actor]
        ).fetchone();
        if row[0] >= limit {
            oldest = now if row[1] is None else row[1];
            delay = int(seconds - (now - oldest)) + 1;
        } else {
            c.execute(
                "INSERT INTO limit_uses (scope, actor, at, until) VALUES (?, ?, ?, ?)",
                [scope, actor, now, now + seconds],
            );
        }
        self.counted += 1;
        if self.sweep_every > 0 and self.counted % self.sweep_every == 0 {
            c.execute("DELETE FROM limit_uses WHERE until <= ?", [now]);
        }
    }
    return delay;
}
