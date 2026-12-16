import os;
import threading;
import from common.contract { DataError }

def scratch(name: str) -> str {
    return os.path.join(os.environ["NEOJAC_TEST_DIR"], name);
}

def tables_of(db: SharedDb) -> list[str] {
    return [
        str(r[0])
        for r in db.rows("SELECT name FROM sqlite_master WHERE type = 'table' ORDER BY name")
    ];
}

def bump(path: str, times: int) {
    db = open_shared(path, "");
    bump_on(db, times);
    db.close();
}

def bump_on(db: SharedDb, times: int) {
    for i in range(times) {
        with db {
            row = db.one("SELECT at FROM limit_uses WHERE scope = 'n' AND actor = 'a'");
            db.run(
                "UPDATE limit_uses SET at = ? WHERE scope = 'n' AND actor = 'a'",
                [float(row[0]) + 1.0],
            );
        }
    }
}

test "a relative path is kept in the data directory, an absolute one where it says" {
    assert kept_at("shared.db", "/data") == "/data/shared.db";
    assert kept_at("/var/x.db", "/data") == "/var/x.db";
    assert kept_at(":memory:", "/data") == ":memory:";
}

test "opening makes the folder, the tables and the WAL journal" {
    db = open_shared("deep/er/shared.db", os.environ["NEOJAC_TEST_DIR"]);
    assert os.path.exists(scratch("deep/er/shared.db"));
    assert tables_of(db) == ["file_pieces", "files", "limit_uses"];
    assert str(db.one("PRAGMA journal_mode")[0]) == "wal";
    assert int(db.one("PRAGMA user_version")[0]) == LAYOUT;
    db.close();
}

test "opening a file twice keeps what was written" {
    path = scratch("again.db");
    first = open_shared(path, "");
    first.run("INSERT INTO limit_uses VALUES ('s', 'a', 1.0, 3.0)");
    second = open_shared(path, "");
    assert float(second.one("SELECT until FROM limit_uses")[0]) == 3.0;
    first.close();
    second.close();
}

test "a transaction that raises keeps nothing" {
    db = open_shared(scratch("undo.db"), "");
    try {
        with db {
            db.run("INSERT INTO limit_uses VALUES ('s', 'a', 1.0, 2.0)");
            with db {
                db.run("INSERT INTO limit_uses VALUES ('s', 'b', 1.0, 2.0)");
            }
            raise ValueError("stop");
        }
    } except ValueError {}
    assert int(db.one("SELECT count(*) FROM limit_uses")[0]) == 0;
    with db {
        db.run("INSERT INTO limit_uses VALUES ('s', 'a', 1.0, 2.0)");
    }
    assert int(db.one("SELECT count(*) FROM limit_uses")[0]) == 1;
    db.close();
}

test "threads that share one connection take turns" {
    db = open_shared(scratch("turns.db"), "");
    db.run("INSERT INTO limit_uses VALUES ('n', 'a', 0.0, 0.0)");
    workers = [threading.Thread(target=lambda { bump_on(db, 50); }) for i in range(4)];
    for w in workers {
        w.start();
    }
    for w in workers {
        w.join();
    }
    assert float(db.one("SELECT at FROM limit_uses")[0]) == 200.0;
    db.close();
}

test "connections that write at once lose no update" {
    path = scratch("busy.db");
    db = open_shared(path, "");
    db.run("INSERT INTO limit_uses VALUES ('n', 'a', 0.0, 0.0)");
    workers = [threading.Thread(target=lambda { bump(path, 50); }) for i in range(4)];
    for w in workers {
        w.start();
    }
    for w in workers {
        w.join();
    }
    assert float(db.one("SELECT at FROM limit_uses")[0]) == 200.0;
    db.close();
}

test "a file of a newer layout is refused" {
    path = scratch("newer.db");
    db = open_shared(path, "");
    db.run(f"PRAGMA user_version = {LAYOUT + 1}");
    db.close();
    try {
        open_shared(path, "");
        assert False, "opened";
    } except DataError as e {
        assert "newer" in str(e);
    }
}

test "a snapshot reads one state while another connection writes, and takes no write" {
    path = scratch("snap.db");
    reader = open_shared(path, "");
    writer = open_shared(path, "");
    writer.run("INSERT INTO limit_uses VALUES ('s', 'a', 1.0, 2.0)");
    with reader.snapshot() {
        assert int(reader.one("SELECT count(*) FROM limit_uses")[0]) == 1;
        writer.run("INSERT INTO limit_uses VALUES ('s', 'b', 1.0, 2.0)");
        assert int(reader.one("SELECT count(*) FROM limit_uses")[0]) == 1;
        try {
            with reader {
                reader.run("DELETE FROM limit_uses");
            }
            assert False, "wrote in a snapshot";
        } except RuntimeError {}
    }
    assert int(reader.one("SELECT count(*) FROM limit_uses")[0]) == 2;
    reader.close();
    writer.close();
}
