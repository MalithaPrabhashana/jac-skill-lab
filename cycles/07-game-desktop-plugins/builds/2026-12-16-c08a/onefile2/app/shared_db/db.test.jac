import subprocess;
import sys;

glob COUNTER_SCHEMA: list[str] = [
    "CREATE TABLE IF NOT EXISTS counter (name TEXT PRIMARY KEY, n INTEGER NOT NULL)",
];

def scratch(name: str) -> str {
    return os.path.join(os.environ["NEOJAC_TEST_DIR"], name);
}

def bump(db: SharedDb, times: int) {
    for i in range(times) {
        with db.writing() as c {
            row = c.execute("SELECT n FROM counter WHERE name = 'x'").fetchone();
            now = 0 if row is None else row[0];
            c.execute(
                "INSERT INTO counter (name, n) VALUES ('x', ?) ON CONFLICT(name) DO UPDATE SET n = "
                "excluded.n",
                [now + 1],
            );
        }
    }
}

def count_of(db: SharedDb) -> int {
    found = db.rows("SELECT n FROM counter WHERE name = 'x'");
    return 0 if len(found) == 0 else found[0][0];
}

def work(task: str, path: str) {
    if task == "bump" {
        mine = open_shared(path, COUNTER_SCHEMA);
        bump(mine, 50);
        mine.close();
    } elif task == "reopen" {
        for j in range(5) {
            again = open_shared(path, COUNTER_SCHEMA);
            bump(again, 1);
            again.close();
        }
    }
}

def in_processes(count: int, task: str, path: str) -> list[str] {
    env = os.environ.copy();
    env["SHARED_DB_TASK"] = task;
    env["SHARED_DB_PATH"] = path;
    started = [
        subprocess.Popen(
            [sys.executable] + sys.argv[1:],
            env=env,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            text=True,
        )
        for i in range(count)
    ];
    failed: list[str] = [];
    for p in started {
        (out, _) = p.communicate();
        if p.returncode != 0 {
            failed.append(f"{p.returncode}: {out}");
        }
    }
    return failed;
}

with entry {
    if "SHARED_DB_TASK" in os.environ {
        code = 0;
        try {
            work(os.environ["SHARED_DB_TASK"], os.environ["SHARED_DB_PATH"]);
        } except Exception as e {
            print(f"{type(e).__name__}: {e}", flush=True);
            code = 1;
        }
        os._exit(code);
    }
}

test "a relative path is taken from the data directory, an absolute one as it is" {
    assert shared_path("shared.db", "/data/app") == "/data/app/shared.db";
    assert shared_path("/var/lib/x.db", "/data/app") == "/var/lib/x.db";
}

test "opening makes the file, its directory and its tables, in WAL mode" {
    path = scratch("deep/dir/shared.db");
    db = open_shared(path, COUNTER_SCHEMA);
    assert os.path.exists(path);
    assert db.rows("PRAGMA journal_mode")[0][0] == "wal";
    assert db.rows("SELECT count(*) FROM counter")[0][0] == 0;
    db.close();
    again = open_shared(path, COUNTER_SCHEMA);
    assert again.rows("SELECT count(*) FROM counter")[0][0] == 0;
    again.close();
}

test "a write that raises is rolled back whole" {
    db = open_shared(scratch("s.db"), COUNTER_SCHEMA);
    bump(db, 1);
    try {
        with db.writing() as c {
            c.execute("UPDATE counter SET n = 99 WHERE name = 'x'");
            raise ValueError("stop");
        }
    } except ValueError {}
    assert count_of(db) == 1;
    bump(db, 1);
    assert count_of(db) == 2;
    db.close();
}

test "threads and two connections to one file lose no write" {
    path = scratch("s.db");
    a = open_shared(path, COUNTER_SCHEMA);
    b = open_shared(path, COUNTER_SCHEMA);
    workers: list[threading.Thread] = [];
    for i in range(6) {
        db = a if i % 2 == 0 else b;
        workers.append(threading.Thread(target=bump, args=(db, 40)));
    }
    for w in workers {
        w.start();
    }
    for w in workers {
        w.join();
    }
    assert count_of(a) == 240;
    assert count_of(b) == 240;
    a.close();
    b.close();
}

test "processes that share the file lose no write" {
    path = scratch("s.db");
    open_shared(path, COUNTER_SCHEMA).close();
    failed = in_processes(4, "bump", path);
    assert len(failed) == 0, f"{failed}";
    db = open_shared(path, COUNTER_SCHEMA);
    assert count_of(db) == 200;
    db.close();
}

test "processes that open a new file at the same moment all open it" {
    path = scratch("fresh/s.db");
    failed = in_processes(8, "reopen", path);
    assert len(failed) == 0, f"{failed}";
    db = open_shared(path, COUNTER_SCHEMA);
    assert count_of(db) == 40;
    db.close();
}

test "a file that is no database is a DataError naming it" {
    path = scratch("not.db");
    with open(path, "w") as f {
        f.write("this is not a database, only text that is long enough to be read as a header");
    }
    try {
        open_shared(path, COUNTER_SCHEMA);
        assert False, "opened";
    } except DataError as e {
        assert e.path == path;
    }
}
