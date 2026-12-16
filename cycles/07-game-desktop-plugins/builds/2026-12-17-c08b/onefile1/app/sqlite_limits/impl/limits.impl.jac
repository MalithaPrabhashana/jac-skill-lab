impl SqliteLimits.postinit {
    self.file = None;
    self.since_sweep = 0;
}

impl SqliteLimits.open(host: dyn Host) {
    self.file = open_shared(file_path(self.path, host), LIMIT_TABLES, self.wait_ms);
}

impl SqliteLimits.kept_as -> str {
    f = self.file;
    if f is None {
        return self.path;
    }
    return f.path;
}

impl SqliteLimits.held -> int {
    f = self.file;
    if f is None {
        raise RuntimeError("sqlite_limits is not open");
    }
    return int(f.rows("select count(*) from limit_uses")[0][0]);
}

impl SqliteLimits.consume(scope: str, actor: str, limit: int, seconds: int) -> int {
    f = self.file;
    if f is None {
        raise RuntimeError("sqlite_limits is not open");
    }
    self.since_sweep += 1;
    sweep = self.sweep_every > 0 and self.since_sweep >= self.sweep_every;
    if sweep {
        self.since_sweep = 0;
    }
    def count(db: any) -> int {
        now = time.time();
        if sweep {
            db.execute("delete from limit_uses where until <= ?", [now]);
        }
        db.execute(
            "delete from limit_uses where scope = ? and actor = ? and at <= ?",
            [scope, actor, now - seconds],
        );
        r = db.execute(
            "select count(*), min(at) from limit_uses where scope = ? and actor = ?", [scope, actor]
        ).fetchone();
        used = int(r[0]);
        if used >= limit {
            if r[1] is None {
                return seconds;
            }
            return int(seconds - (now - float(r[1]))) + 1;
        }
        db.execute(
            "insert into limit_uses (scope, actor, at, until) values (?, ?, ?, ?)",
            [scope, actor, now, now + seconds],
        );
        return 0;
    }
    return int(f.write(count));
}
