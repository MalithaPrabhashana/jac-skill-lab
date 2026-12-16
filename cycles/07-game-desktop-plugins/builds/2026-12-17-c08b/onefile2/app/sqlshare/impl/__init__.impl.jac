impl is_busy(e: Exception) -> bool {
    said = str(e).lower();
    return "locked" in said or "busy" in said;
}

impl rows_of(db: any, sql: str, args: tuple[any, ...] = ()) -> list[any] {
    cur = db.execute(sql, args);
    try {
        return cur.fetchall();
    } finally {
        cur.close();
    }
}

impl first_of(db: any, sql: str, args: tuple[any, ...] = ()) -> any {
    got = rows_of(db, sql, args);
    return got[0] if len(got) > 0 else None;
}

impl run(db: any, sql: str, args: tuple[any, ...] = ()) -> int {
    cur = db.execute(sql, args);
    try {
        cur.fetchall();
        return int(cur.rowcount);
    } finally {
        cur.close();
    }
}

impl kept_at(path: str, host: dyn Host) -> str {
    return path if path != "" else os.path.join(host.data_dir(), FILE_NAME);
}

impl Shared.postinit {
    self.db = None;
    self.turn = threading.RLock();
}

impl Shared.connect {
    d = os.path.dirname(self.path);
    if d != "" {
        os.makedirs(d, exist_ok=True);
    }
    self.db = sqlite3.connect(
        self.path, timeout=0.0, isolation_level=None, check_same_thread=False
    );
    rows_of(self.db, "pragma busy_timeout = 0");
    self.retrying(lambda -> any { rows_of(self.db, "pragma journal_mode = wal") });
}

impl Shared.open_part(part: str, version: int, tables: list[str]) {
    def lay_out(db: any) -> any {
        run(db, PARTS_TABLE);
        r = first_of(db, "select version from sqlshare_parts where part = ?", (part,));
        kept = int(r[0]) if r is not None else -1;
        if kept == version {
            return None;
        }
        if kept == -1 {
            for t in tables {
                run(db, t);
            }
            run(db, "insert into sqlshare_parts (part, version) values (?, ?)", (part, version));
            return None;
        }
        reads = f"(layout {kept}; this one reads layout {version})";
        if kept > version {
            raise DataError(
                path=self.path, problem=f"keeps {part} as a newer {part} writes it {reads}"
            );
        }
        raise DataError(
            path=self.path,
            problem=f"keeps {part} as an older {part} wrote it, which this one can't upgrade "
                f"{reads}",
        );
    }

    with self.turn {
        if self.db is None {
            self.connect();
        }
        self.write(lay_out);
    }
}

impl Shared.once(begin: str, work: Callable[[any], any]) -> any {
    with self.turn {
        run(self.db, begin);
        try {
            done = work(self.db);
            run(self.db, "commit");
            return done;
        } except Exception {
            if self.db.in_transaction {
                run(self.db, "rollback");
            }
            raise;
        }
    }
}

impl Shared.retrying(attempt: Callable[[], any]) -> any {
    deadline = time.monotonic() + self.busy_ms / 1000.0;
    pause = 0.001;
    while True {
        try {
            return attempt();
        } except sqlite3.OperationalError as e {
            if not is_busy(e) or time.monotonic() >= deadline {
                raise;
            }
        }
        time.sleep(pause + random.random() * pause);
        pause = min(pause * 2, 0.05);
    }
}

impl Shared.write(work: Callable[[any], any]) -> any {
    return self.retrying(lambda -> any { self.once("begin immediate", work) });
}

impl Shared.read(work: Callable[[any], any]) -> any {
    return self.retrying(lambda -> any { self.once("begin", work) });
}

impl Shared.parts -> dict[str, int] {
    def all_parts(db: any) -> any {
        found: dict[str, int] = {};
        for r in rows_of(db, "select part, version from sqlshare_parts order by part") {
            found[str(r[0])] = int(r[1]);
        }
        return found;
    }

    return self.read(all_parts);
}

impl Shared.close {
    with self.turn {
        if self.db is not None {
            self.db.close();
            self.db = None;
        }
    }
}

impl open_shared(
    path: str, part: str, version: int, tables: list[str], busy_ms: int = 30000
) -> Shared {
    s = Shared(path=path, busy_ms=busy_ms);
    s.open_part(part, version, tables);
    return s;
}
