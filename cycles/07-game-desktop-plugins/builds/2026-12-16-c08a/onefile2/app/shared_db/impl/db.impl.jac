impl SharedDb.postinit {
    self.conn = None;
    self.lock = threading.Lock();
}

impl SharedDb.open -> SharedDb {
    parent = os.path.dirname(self.path);
    if parent {
        os.makedirs(parent, exist_ok=True);
    }
    try {
        self.conn = retried(lambda { self.connect_once() }, self.busy_ms);
    } except sqlite3.DatabaseError as e {
        raise DataError(path=self.path, problem=str(e));
    }
    return self;
}

impl SharedDb.connect_once -> sqlite3.Connection {
    conn = sqlite3.connect(
        self.path, timeout=self.busy_ms / 1000.0, check_same_thread=False, autocommit=True
    );
    try {
        conn.execute(f"PRAGMA busy_timeout = {self.busy_ms}");
        conn.execute("PRAGMA journal_mode = WAL");
        conn.execute("PRAGMA synchronous = NORMAL");
        conn.execute("BEGIN IMMEDIATE");
        for statement in self.schema {
            conn.execute(statement);
        }
        conn.execute("COMMIT");
    } except BaseException as e {
        conn.close();
        raise e;
    }
    return conn;
}

impl SharedDb.connection -> sqlite3.Connection {
    conn = self.conn;
    if conn is None {
        raise RuntimeError(f"{self.path} is not open");
    }
    return conn;
}

impl SharedDb.rows(sql: str, params: list[any] = []) -> list[any] {
    with self.lock {
        conn = self.connection();
        return retried(lambda { conn.execute(sql, params).fetchall() }, self.busy_ms);
    }
}

impl SharedDb.writing -> Writing {
    return Writing(db=self);
}

impl SharedDb.close {
    with self.lock {
        if self.conn is not None {
            self.conn.close();
            self.conn = None;
        }
    }
}

impl Writing.__enter__ -> sqlite3.Connection {
    self.db.lock.acquire();
    try {
        conn = self.db.connection();
        retried(lambda { conn.execute("BEGIN IMMEDIATE") }, self.db.busy_ms);
        return conn;
    } except BaseException as e {
        self.db.lock.release();
        raise e;
    }
}

impl Writing.__exit__(exc_type: any, exc: any, tb: any) -> bool {
    try {
        conn = self.db.connection();
        if exc is None {
            retried(lambda { conn.execute("COMMIT") }, self.db.busy_ms);
        } else {
            conn.execute("ROLLBACK");
        }
    } finally {
        self.db.lock.release();
    }
    return False;
}

impl transient(e: sqlite3.OperationalError) -> bool {
    name = str(e.sqlite_errorname or "");
    if name.startswith("SQLITE_BUSY")
        or name.startswith("SQLITE_LOCKED")
        or name == "SQLITE_PROTOCOL"
    {
        return True;
    }
    text = str(e);
    return "locked" in text or "busy" in text or "locking protocol" in text;
}

impl retried(step: Callable[[], any], busy_ms: int) -> any {
    give_up = time.monotonic() + busy_ms / 1000.0;
    while True {
        try {
            return step();
        } except sqlite3.OperationalError as e {
            if not transient(e) or time.monotonic() > give_up {
                raise e;
            }
            time.sleep(0.01);
        }
    }
}

impl shared_path(path: str, data_dir: str) -> str {
    if os.path.isabs(path) {
        return path;
    }
    return os.path.join(data_dir, path);
}

impl open_shared(path: str, schema: list[str], busy_ms: int = 10000) -> SharedDb {
    return SharedDb(path=path, schema=schema, busy_ms=busy_ms).open();
}
