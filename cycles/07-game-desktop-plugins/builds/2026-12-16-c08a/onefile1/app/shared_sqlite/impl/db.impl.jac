impl SharedDb.postinit {
    self.conn = None;
    self.turn = threading.RLock();
    self.depth = 0;
    self.kind = "";
}

impl SharedDb.connection -> sqlite3.Connection {
    if self.conn is None {
        raise RuntimeError(f"the shared SQLite file {self.path} is not open");
    }
    return self.conn;
}

impl SharedDb.open_file {
    folder = os.path.dirname(self.path);
    if folder {
        os.makedirs(folder, exist_ok=True);
    }
    try {
        self.conn = sqlite3.connect(
            self.path, timeout=self.busy_seconds, isolation_level=None, check_same_thread=False
        );
    } except sqlite3.Error as e {
        raise DataError(self.path, f"can't be opened: {e}");
    }
    c = self.connection();
    c.execute("PRAGMA busy_timeout = 0");
    self.retried("PRAGMA journal_mode = WAL");
    c.execute("PRAGMA synchronous = NORMAL");
    with self {
        found = int(c.execute("PRAGMA user_version").fetchone()[0]);
        if found > LAYOUT {
            raise DataError(self.path, f"has layout {found}, newer than this program's {LAYOUT}");
        }
        for statement in TABLES {
            c.execute(statement);
        }
        if found < LAYOUT {
            c.execute(f"PRAGMA user_version = {LAYOUT}");
        }
    }
}

impl SharedDb.retried(statement: str, args: list[any] = []) -> any {
    deadline = time.monotonic() + self.busy_seconds;
    pause = 0.0005;
    while True {
        try {
            return self.connection().execute(statement, args);
        } except sqlite3.OperationalError as e {
            text = str(e);
            if ("locked" not in text and "busy" not in text) or time.monotonic() >= deadline {
                raise;
            }
            time.sleep(pause * (0.5 + random.random()));
            pause = min(pause * 2, 0.01);
        }
    }
}

impl SharedDb.enter(kind: str) {
    self.turn.acquire();
    try {
        if self.depth == 0 {
            self.retried(f"BEGIN {kind}");
            self.kind = kind;
        } elif kind == "IMMEDIATE" and self.kind != "IMMEDIATE" {
            raise RuntimeError("a write can't be made inside a snapshot of the shared file");
        }
    } except Exception {
        self.turn.release();
        raise;
    }
    self.depth += 1;
}

impl SharedDb.leave(failed: bool) {
    try {
        self.depth -= 1;
        if self.depth == 0 {
            if failed {
                self.connection().execute("ROLLBACK");
            } else {
                try {
                    self.connection().execute("COMMIT");
                } except sqlite3.Error {
                    self.connection().execute("ROLLBACK");
                    raise;
                }
            }
        }
    } finally {
        self.turn.release();
    }
}

impl SharedDb.__enter__ -> SharedDb {
    self.enter("IMMEDIATE");
    return self;
}

impl SharedDb.__exit__(exc_type: any, exc: any, tb: any) -> bool {
    self.leave(exc is not None);
    return False;
}

impl SharedDb.snapshot -> Snapshot {
    return Snapshot(db=self);
}

impl Snapshot.__enter__ -> SharedDb {
    self.db.enter("DEFERRED");
    return self.db;
}

impl Snapshot.__exit__(exc_type: any, exc: any, tb: any) -> bool {
    self.db.leave(exc is not None);
    return False;
}

impl SharedDb.rows(sql: str, args: list[any] = []) -> list[any] {
    with self.turn {
        return self.retried(sql, args).fetchall();
    }
}

impl SharedDb.one(sql: str, args: list[any] = []) -> any {
    with self.turn {
        return self.retried(sql, args).fetchone();
    }
}

impl SharedDb.run(sql: str, args: list[any] = []) -> int {
    with self.turn {
        return self.retried(sql, args).rowcount;
    }
}

impl SharedDb.close {
    with self.turn {
        if self.conn is not None {
            self.conn.close();
            self.conn = None;
        }
    }
}

impl kept_at(path: str, data_dir: str) -> str {
    if path == ":memory:" or os.path.isabs(path) {
        return path;
    }
    return os.path.join(data_dir, path);
}

impl open_shared(path: str, data_dir: str, busy_seconds: float = 10.0) -> SharedDb {
    db = SharedDb(path=kept_at(path, data_dir), busy_seconds=busy_seconds);
    db.open_file();
    return db;
}
