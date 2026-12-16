impl file_path(setting: str, host: dyn Host) -> str {
    if setting == "" {
        return os.path.join(host.data_dir(), DEFAULT_FILE);
    }
    given = os.path.expanduser(setting);
    if os.path.isabs(given) {
        return given;
    }
    return os.path.join(host.data_dir(), given);
}

impl busy(e: Exception) -> bool {
    said = str(e).lower();
    return "locked" in said or "busy" in said;
}

impl SharedFile.postinit {
    self.db = None;
    self.turn = threading.Lock();
}

impl SharedFile.connected(tables: list[str]) -> any {
    db = sqlite3.connect(
        self.path, timeout=self.wait_ms / 1000.0, isolation_level=None, check_same_thread=False
    );
    try {
        db.execute(f"pragma busy_timeout = {self.wait_ms}");
        db.execute("pragma journal_mode = wal");
        db.execute("pragma synchronous = normal");
        db.execute("begin immediate");
        for t in tables {
            db.execute(t);
        }
        db.execute("commit");
    } except sqlite3.Error as e {
        if db.in_transaction {
            db.execute("rollback");
        }
        db.close();
        raise e;
    }
    return db;
}

impl SharedFile.open(tables: list[str]) {
    d = os.path.dirname(self.path);
    try {
        if d != "" {
            os.makedirs(d, exist_ok=True);
        }
    } except OSError as e {
        raise DataError(path=self.path, problem=f"could not be opened: {e}");
    }
    deadline = time.time() + self.wait_ms / 1000.0;
    pause = 0.002;
    while self.db is None {
        try {
            self.db = self.connected(tables);
        } except sqlite3.Error as e {
            if not busy(e) or time.time() >= deadline {
                raise DataError(path=self.path, problem=f"could not be opened: {e}");
            }
            time.sleep(pause);
            pause = min(pause * 2, 0.1);
        }
    }
}

impl SharedFile.transact(start: str, work: Callable[[any], any]) -> any {
    deadline = time.time() + self.wait_ms / 1000.0;
    pause = 0.002;
    with self.turn {
        while True {
            try {
                self.db.execute(start);
                out = work(self.db);
                self.db.execute("commit");
                return out;
            } except sqlite3.OperationalError as e {
                if self.db.in_transaction {
                    self.db.execute("rollback");
                }
                if not busy(e) or time.time() >= deadline {
                    raise e;
                }
            } except Exception as e {
                if self.db.in_transaction {
                    self.db.execute("rollback");
                }
                raise e;
            }
            time.sleep(pause);
            pause = min(pause * 2, 0.1);
        }
    }
    return None;
}

impl SharedFile.rows(sql: str, params: list[any] = []) -> list[any] {
    def work(db: any) -> list[any] {
        return db.execute(sql, params).fetchall();
    }
    return self.transact("begin", work);
}

impl SharedFile.reading(work: Callable[[any], any]) -> any {
    return self.transact("begin", work);
}

impl SharedFile.write(work: Callable[[any], any]) -> any {
    return self.transact("begin immediate", work);
}

impl SharedFile.close {
    with self.turn {
        if self.db is not None {
            self.db.close();
            self.db = None;
        }
    }
}

impl open_shared(path: str, tables: list[str], wait_ms: int = 30000) -> SharedFile {
    f = SharedFile(path=path, wait_ms=wait_ms);
    f.open(tables);
    return f;
}
