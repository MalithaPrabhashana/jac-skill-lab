impl SharedLimits.postinit {
    self.db = None;
    self.since_sweep = 0;
}

impl SharedLimits.open(host: dyn Host) {
    self.db = open_shared(self.path, host.data_dir(), self.busy_seconds);
}

impl SharedLimits.kept -> SharedDb {
    if self.db is None {
        raise RuntimeError("shared_limits was asked to count before it was opened");
    }
    return self.db;
}

impl SharedLimits.consume(scope: str, actor: str, limit: int, seconds: int) -> int {
    db = self.kept();
    with db {
        now = time.time();
        self.since_sweep += 1;
        if self.since_sweep >= self.sweep_every {
            self.since_sweep = 0;
            db.run("DELETE FROM limit_uses WHERE until <= ?", [now]);
        }
        db.run(
            "DELETE FROM limit_uses WHERE scope = ? AND actor = ? AND at <= ?",
            [scope, actor, now - seconds],
        );
        row = db.one(
            "SELECT count(*), min(at) FROM limit_uses WHERE scope = ? AND actor = ?", [scope, actor]
        );
        if int(row[0]) >= limit {
            if row[1] is None {
                return max(seconds, 1);
            }
            return int(seconds - (now - float(row[1]))) + 1;
        }
        db.run(
            "INSERT INTO limit_uses (scope, actor, at, until) VALUES (?, ?, ?, ?)",
            [scope, actor, now, now + seconds],
        );
        return 0;
    }
}

impl SharedLimits.held -> int {
    return int(self.kept().one("SELECT count(*) FROM limit_uses")[0]);
}
