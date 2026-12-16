import os;
import from common.contract { DataError, Secret }
import threading;

obj TestHost(Host) {
    def data_dir -> str {
        return os.environ["NEOJAC_TEST_DIR"];
    }

    def upgraded(what: str) {}

    def secret(s: Secret) -> str {
        return "";
    }
}

glob TABLES: list[str] = [
    "create table if not exists tally (k text primary key, n integer not null)",
];

def bump(db: any) -> int {
    n = 0;
    for r in db.execute("select n from tally where k = 'a'") {
        n = int(r[0]);
    }
    db.execute("insert or replace into tally (k, n) values ('a', ?)", [n + 1]);
    return n + 1;
}

test "an empty path is shared.db in the data directory, a relative one is under it" {
    h = TestHost();
    d = os.environ["NEOJAC_TEST_DIR"];
    assert file_path("", h) == os.path.join(d, "shared.db");
    assert file_path("x/y.db", h) == os.path.join(d, "x", "y.db");
    assert file_path("/tmp/z.db", h) == "/tmp/z.db";
}

test "opening twice keeps the tables and what was written" {
    p = os.path.join(os.environ["NEOJAC_TEST_DIR"], "sub", "s.db");
    a = open_shared(p, TABLES);
    assert a.write(bump) == 1;
    a.close();
    b = open_shared(p, TABLES);
    assert b.write(bump) == 2;
    assert b.rows("select n from tally where k = ?", ["a"])[0][0] == 2;
    assert b.rows("pragma journal_mode")[0][0] == "wal";
}

test "a write that raises leaves nothing behind" {
    p = os.path.join(os.environ["NEOJAC_TEST_DIR"], "s.db");
    a = open_shared(p, TABLES);
    a.write(bump);
    def failing(db: any) -> any {
        bump(db);
        raise ValueError("no");
    }
    raised = False;
    try {
        a.write(failing);
    } except ValueError {
        raised = True;
    }
    assert raised;
    assert a.rows("select n from tally")[0][0] == 1;
}

test "many connections writing at once lose no write" {
    p = os.path.join(os.environ["NEOJAC_TEST_DIR"], "s.db");
    files = [open_shared(p, TABLES) for i in range(4)];
    def work(f: SharedFile) {
        for j in range(50) {
            f.write(bump);
        }
    }
    threads = [threading.Thread(target=work, args=(f,)) for f in files];
    for t in threads {
        t.start();
    }
    for t in threads {
        t.join();
    }
    assert files[0].rows("select n from tally")[0][0] == 200;
}

test "processes writing at once lose no write" {
    p = os.path.join(os.environ["NEOJAC_TEST_DIR"], "s.db");
    kids: list[int] = [];
    for i in range(4) {
        pid = os.fork();
        if pid == 0 {
            f = open_shared(p, TABLES);
            for j in range(50) {
                f.write(bump);
            }
            f.close();
            os._exit(0);
        }
        kids.append(pid);
    }
    for pid in kids {
        (got, status) = os.waitpid(pid, 0);
        assert os.waitstatus_to_exitcode(status) == 0;
    }
    assert open_shared(p, TABLES).rows("select n from tally")[0][0] == 200;
}

test "a read sees one moment of the file" {
    p = os.path.join(os.environ["NEOJAC_TEST_DIR"], "s.db");
    a = open_shared(p, TABLES);
    b = open_shared(p, TABLES);
    a.write(bump);
    def twice(db: any) -> list[int] {
        first = int(db.execute("select n from tally").fetchone()[0]);
        b.write(bump);
        second = int(db.execute("select n from tally").fetchone()[0]);
        return [first, second];
    }
    assert a.reading(twice) == [1, 1];
    assert a.rows("select n from tally")[0][0] == 2;
}

test "a file that cannot be made is a DataError naming it" {
    blocker = os.path.join(os.environ["NEOJAC_TEST_DIR"], "plain");
    with open(blocker, "w") as f {
        f.write("x");
    }
    said = "";
    try {
        open_shared(os.path.join(blocker, "s.db"), TABLES);
    } except DataError as e {
        said = str(e);
    }
    assert said.startswith(os.path.join(blocker, "s.db") + " could not be opened");
}
