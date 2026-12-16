impl SharedLimits.postinit {
    self.kept = None;
    self.calls = 0;
}

impl SharedLimits.open(host: dyn Host) {
    if self.busy_ms < 0 or self.sweep_every < 1 {
        raise ValueError("shared_limits: busy_ms is at least 0 and sweep_every at least 1");
    }
    self.kept = open_shared(kept_at(self.path, host), PART, LAYOUT, TABLES, self.busy_ms);
}

impl SharedLimits.file -> Shared {
    k = self.kept;
    if k is None {
        raise RuntimeError("shared_limits is used before it is opened");
    }
    return k;
}

impl SharedLimits.consume(scope: str, actor: str, limit: int, seconds: int) -> int {
    self.calls += 1;
    sweeping = self.calls % self.sweep_every == 0;

    def count(db: any) -> any {
        now = time.time();
        if sweeping {
            run(db, "delete from sl_uses where until <= ?", (now,));
        }
        run(
            db,
            "delete from sl_uses where scope = ? and actor = ? and at <= ?",
            (scope, actor, now - seconds),
        );
        r = first_of(
            db,
            "select count(*), min(at) from sl_uses where scope = ? and actor = ?",
            (scope, actor),
        );
        used = int(r[0]);
        if used >= limit {
            if used == 0 {
                return seconds;
            }
            return int(seconds - (now - float(r[1]))) + 1;
        }
        run(
            db,
            "insert into sl_uses (scope, actor, at, until) values (?, ?, ?, ?)",
            (scope, actor, now, now + seconds),
        );
        return 0;
    }

    return int(self.file().write(count));
}

impl SharedLimits.sweep -> int {
    return int(
        self.file().write(
            lambda (db: any) -> any {
                run(db, "delete from sl_uses where until <= ?", (time.time(),))
            },
        ),
    );
}

impl SharedLimits.held -> int {
    return int(
        self.file().read(
            lambda (db: any) -> any { first_of(db, "select count(*) from sl_uses")[0] }
        ),
    );
}
