impl open_shared(path: str, tables: list[str]) -> any {
    folder = os.path.dirname(path);
    if folder != "" {
        os.makedirs(folder, exist_ok=True);
    }
    db = sqlite3.connect(path, timeout=30.0, isolation_level=None, check_same_thread=False);
    db.execute("pragma journal_mode = wal");
    db.execute("pragma synchronous = normal");
    write_begin(db);
    try {
        for t in tables {
            db.execute(t);
        }
        write_end(db);
    } except Exception as e {
        write_cancel(db);
        db.close();
        raise e;
    }
    return db;
}

impl write_begin(db: any) {
    db.execute("begin immediate");
}

impl write_end(db: any) {
    db.execute("commit");
}

impl write_cancel(db: any) {
    db.execute("rollback");
}
