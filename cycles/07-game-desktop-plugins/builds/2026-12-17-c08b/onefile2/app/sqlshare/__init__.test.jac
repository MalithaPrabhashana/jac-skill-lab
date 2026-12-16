import os;
import sqlite3;
import subprocess;
import sys;
import threading;
import time;
import from common.contract { DataError, Host, Secret }

obj TestHost(Host) {
    def data_dir -> str {
        return os.environ["NEOJAC_TEST_DIR"];
    }

    def upgraded(what: str) {}

    def secret(s: Secret) -> str {
        return "";
    }
}

glob COUNTER: list[str] = ["create table counter (name text primary key, n integer not null)"];

def bump(db: any) -> any {
    r = first_of(db, "select n from counter where name = 'c'");
    n = int(r[0]) if r is not None else 0;
    run(db, "insert or replace into counter (name, n) values ('c', ?)", (n + 1,));
    return n + 1;
}

def count_of(db: any) -> any {
    r = first_of(db, "select n from counter where name = 'c'");
    return int(r[0]) if r is not None else 0;
}

def in_workers(name: str, n: int, key: str, value: str) {
    env: dict[str, str] = dict(os.environ);
    env[key] = value;
    started = [
        subprocess.Popen(
            [sys.argv[0], "--test", name],
            env=env,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            text=True,
        )
        for i in range(n)
    ];
    for w in started {
        (out, err) = w.communicate();
        assert w.returncode == 0, f"a worker failed: {out}";
    }
}

test "an empty path keeps the file in the host's data directory" {
    h = TestHost();
    assert kept_at("", h) == os.path.join(os.environ["NEOJAC_TEST_DIR"], "sqlshare.db");
    assert kept_at("/x/y.db", h) == "/x/y.db";
}

test "opening a part makes its tables and records its layout" {
    p = os.path.join(os.environ["NEOJAC_TEST_DIR"], "deep", "dir", "s.db");
    s = open_shared(p, "count", 1, COUNTER);
    assert os.path.exists(p);
    assert s.parts() == {"count": 1};
    assert s.write(bump) == 1;
    s.close();
}

test "the file is in WAL mode" {
    p = os.path.join(os.environ["NEOJAC_TEST_DIR"], "s.db");
    s = open_shared(p, "count", 1, COUNTER);
    s.close();
    db = sqlite3.connect(p);
    mode = "";
    for r in db.execute("pragma journal_mode") {
        mode = str(r[0]);
    }
    db.close();
    assert mode == "wal", mode;
}

test "opening a part again keeps what it holds" {
    p = os.path.join(os.environ["NEOJAC_TEST_DIR"], "s.db");
    a = open_shared(p, "count", 1, COUNTER);
    a.write(bump);
    a.write(bump);
    a.close();
    b = open_shared(p, "count", 1, COUNTER);
    assert b.read(count_of) == 2;
    b.close();
}

test "two parts live in one file" {
    p = os.path.join(os.environ["NEOJAC_TEST_DIR"], "s.db");
    a = open_shared(p, "count", 1, COUNTER);
    b = open_shared(p, "notes", 3, ["create table notes (t text)"]);
    assert a.parts() == {"count": 1, "notes": 3};
    b.write(lambda (db: any) -> any { run(db, "insert into notes (t) values ('hi')") });
    assert a.write(bump) == 1;
    a.close();
    b.close();
}

test "a layout of another version is refused, newer and older" {
    p = os.path.join(os.environ["NEOJAC_TEST_DIR"], "s.db");
    open_shared(p, "count", 2, COUNTER).close();
    try {
        open_shared(p, "count", 1, COUNTER);
        assert False, "opened a newer layout";
    } except DataError as e {
        assert "newer count" in str(e), str(e);
    }
    try {
        open_shared(p, "count", 3, COUNTER);
        assert False, "opened an older layout";
    } except DataError as e {
        assert "older count" in str(e), str(e);
    }
}

test "a write that raises keeps nothing" {
    p = os.path.join(os.environ["NEOJAC_TEST_DIR"], "s.db");
    s = open_shared(p, "count", 1, COUNTER);
    s.write(bump);
    def bump_then_fail(db: any) -> any {
        bump(db);
        raise ValueError("no");
    }
    try {
        s.write(bump_then_fail);
        assert False, "did not raise";
    } except ValueError {}
    assert s.read(count_of) == 1;
    assert s.write(bump) == 2;
    s.close();
}

test "connections counting at once lose no count" {
    p = os.path.join(os.environ["NEOJAC_TEST_DIR"], "s.db");
    open_shared(p, "count", 1, COUNTER).close();
    def worker {
        s = open_shared(p, "count", 1, COUNTER, busy_ms=60000);
        for i in range(50) {
            s.write(bump);
        }
        s.close();
    }
    ts = [threading.Thread(target=worker) for i in range(6)];
    for t in ts {
        t.start();
    }
    for t in ts {
        t.join();
    }
    s = open_shared(p, "count", 1, COUNTER);
    assert s.read(count_of) == 300, str(s.read(count_of));
    s.close();
}

test "worker: bumps the counter of the file SQLSHARE_DB names" {
    p = os.environ.get("SQLSHARE_DB", "");
    if p != "" {
        s = open_shared(p, "count", 1, COUNTER, busy_ms=60000);
        for j in range(100) {
            s.write(bump);
        }
        s.close();
    }
}

test "processes counting at once lose no count" {
    p = os.path.join(os.environ["NEOJAC_TEST_DIR"], "s.db");
    open_shared(p, "count", 1, COUNTER).close();
    in_workers("worker: bumps the counter of the file SQLSHARE_DB names", 4, "SQLSHARE_DB", p);
    s = open_shared(p, "count", 1, COUNTER);
    assert s.read(count_of) == 400, str(s.read(count_of));
    s.close();
}

test "threads sharing one connection lose no count" {
    p = os.path.join(os.environ["NEOJAC_TEST_DIR"], "s.db");
    s = open_shared(p, "count", 1, COUNTER);
    def worker {
        for i in range(50) {
            s.write(bump);
        }
    }
    ts = [threading.Thread(target=worker) for i in range(4)];
    for t in ts {
        t.start();
    }
    for t in ts {
        t.join();
    }
    assert s.read(count_of) == 200;
    s.close();
}

test "a connection that read part of a result still writes after another has written" {
    p = os.path.join(os.environ["NEOJAC_TEST_DIR"], "s.db");
    a = open_shared(p, "count", 1, COUNTER, busy_ms=2000);
    b = open_shared(p, "count", 1, COUNTER, busy_ms=2000);
    a.write(
        lambda (db: any) -> any {
            run(db, "insert into counter (name, n) values ('x', 1), ('y', 2), ('z', 3)")
        },
    );
    assert int(
        a.read(lambda (db: any) -> any { first_of(db, "select n from counter order by name") })[0]
    )
        == 1;
    b.write(bump);
    assert a.write(bump) == 2;
    a.close();
    b.close();
}

test "rows_of, first_of and run close what they open" {
    p = os.path.join(os.environ["NEOJAC_TEST_DIR"], "s.db");
    s = open_shared(p, "count", 1, COUNTER);
    def check(db: any) -> any {
        assert run(db, "insert into counter (name, n) values ('a', 1), ('b', 2)") == 2;
        assert [tuple(r) for r in rows_of(db, "select name, n from counter order by name")] == [
            ("a", 1),
            ("b", 2),
        ];
        assert first_of(db, "select n from counter where name = ?", ("zz",)) is None;
        return int(first_of(db, "select count(*) from counter")[0]);
    }
    assert s.write(check) == 2;
    s.close();
}

test "a thread waiting for the file lets the thread that holds it finish" {
    p = os.path.join(os.environ["NEOJAC_TEST_DIR"], "s.db");
    a = open_shared(p, "count", 1, COUNTER, busy_ms=3000);
    b = open_shared(p, "count", 1, COUNTER, busy_ms=3000);
    held = threading.Event();
    def hold(db: any) -> any {
        bump(db);
        held.set();
        time.sleep(0.3);
        return None;
    }
    t = threading.Thread(target=lambda { a.write(hold); });
    t.start();
    held.wait();
    began = time.monotonic();
    assert b.write(bump) == 2;
    waited = time.monotonic() - began;
    t.join();
    assert waited < 1.5, f"waited {waited}s for a lock held 0.3s";
    a.close();
    b.close();
}
