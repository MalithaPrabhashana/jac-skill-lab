impl shared_path(path: str, data_dir: str) -> str {
    return path if path != "" else os.path.join(data_dir, "shared.db");
}

impl open_shared(path: str) -> any {
    folder = os.path.dirname(path);
    if folder != "" {
        os.makedirs(folder, exist_ok=True);
    }
    for attempt in range(600) {
        db = sqlite3.connect(path, timeout=30.0, isolation_level=None, check_same_thread=False);
        db.execute("pragma busy_timeout = 30000");
        try {
            db.execute("pragma journal_mode = wal");
            db.execute("begin immediate");
            for table in SHARED_TABLES {
                db.execute(table);
            }
            db.execute("commit");
            return db;
        } except sqlite3.OperationalError as e {
            db.close();
            if "locked" not in str(e) or attempt == 599 {
                raise e;
            }
        }
        time.sleep(0.05);
    }
    raise RuntimeError(f"could not open {path}");
}
