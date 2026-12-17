import threading;
import os;

test "shared_path defaults to a file in the data directory" {
    assert shared_path("", "/data/app") == os.path.join("/data/app", "shared.db");
}

test "shared_path keeps the path it is given" {
    assert shared_path("/var/lib/shared/app.db", "/data/app") == "/var/lib/shared/app.db";
}

test "open makes the tables, and a second open keeps what was written" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "nested", "shared.db");
    first = open_shared(path);
    first.execute(
        "insert into limit_uses (scope, actor, used, seconds) values ('s', 'a', 1.0, 60)"
    );
    first.close();
    second = open_shared(path);
    names = sorted([
        r[0]
        for r in second.execute("select name from sqlite_master where type = 'table'").fetchall()
    ]);
    assert names == ["kept_files", "kept_pieces", "limit_uses"], f"tables were {names}";
    assert second.execute("select count(*) from limit_uses").fetchone()[0] == 1;
    second.close();
}

test "two connections to one file see each other's writes" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "shared.db");
    a = open_shared(path);
    b = open_shared(path);
    a.execute("begin immediate");
    a.execute(
        "insert into kept_files (id, ctype, size, made, whole) values ('f', 'text/plain', 0, 1.0, "
        "0)",
    );
    a.execute("commit");
    assert b.execute("select count(*) from kept_files where id = 'f'").fetchone()[0] == 1;
    a.close();
    b.close();
}

def open_once(path: str, failed: list[str]) {
    try {
        db = open_shared(path);
        db.close();
    } except Exception as e {
        failed.append(str(e));
    }
}

test "many opens of a new file at once all succeed" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "race", "shared.db");
    failed: list[str] = [];
    workers = [threading.Thread(target=open_once, args=(path, failed)) for i in range(16)];
    for w in workers {
        w.start();
    }
    for w in workers {
        w.join();
    }
    assert failed == [], f"{len(failed)} opens failed: {failed[:2]}";
}
