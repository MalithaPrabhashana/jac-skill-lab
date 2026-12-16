import os;
import sqlite3;
import subprocess;
import sys;
import from common.contract { Host, Secret }

obj TestHost(Host) {
    def data_dir -> str {
        return os.environ["NEOJAC_TEST_DIR"];
    }

    def upgraded(what: str) {}

    def secret(s: Secret) -> str {
        return "";
    }
}

def opened(path: str = "", piece_bytes: int = 4) -> SharedFiles {
    f = SharedFiles(path=path, piece_bytes=piece_bytes);
    f.open(TestHost());
    return f;
}

def in_dir(name: str) -> str {
    return os.path.join(os.environ["NEOJAC_TEST_DIR"], name);
}

def sent(f: SharedFiles, id: str, data: bytes, ctype: str = "text/plain") -> Kept {
    f.begin(id, ctype);
    at = 0;
    while at < len(data) {
        at = f.append(id, at, data[at:at + f.piece()]);
    }
    return f.finish(id);
}

test "a file sent in pieces reads back whole" {
    f = opened();
    k = sent(f, "a1", b"hello, shared world");
    assert k.id == "a1" and k.size == 19 and k.ctype == "text/plain" and k.whole;
    assert f.read("a1", 0, 1000) == b"hello, shared world";
}

test "the default file is sqlshare.db in the data directory, and path moves it" {
    opened();
    assert os.path.exists(in_dir("sqlshare.db"));
    p = in_dir("other/files.db");
    g = opened(path=p);
    assert g.kept_as() == p and os.path.exists(p);
}

test "a piece is as many bytes as the setting says" {
    assert opened().piece() == 4;
    assert SharedFiles().piece_bytes == 1048576;
}

test "each piece is kept as a row as it arrives" {
    f = opened();
    f.begin("p", "text/plain");
    f.append("p", 0, b"abcd");
    f.append("p", 4, b"ef");
    db = sqlite3.connect(in_dir("sqlshare.db"));
    rows = [
        (int(r[0]), bytes(r[1]))
        for r in db.execute("select at, data from sf_pieces where id = 'p' order by at")
    ];
    db.close();
    assert rows == [(0, b"abcd"), (4, b"ef")];
}

test "a range is read across pieces" {
    f = opened();
    sent(f, "r", b"0123456789");
    assert f.read("r", 3, 4) == b"3456";
    assert f.read("r", 2, 1) == b"2";
    assert f.read("r", 7, 100) == b"789";
    assert f.read("r", 0, 10) == b"0123456789";
    assert f.read("r", 10, 5) == b"";
    assert f.read("r", 4, 0) == b"";
}

test "a file begun but not finished is not whole, and is not read" {
    f = opened();
    f.begin("half", "text/plain");
    f.append("half", 0, b"abcd");
    k = f.stat("half");
    assert k is not None and not k.whole and k.size == 4;
    listed = [x for x in f.every() if x.id == "half"];
    assert len(listed) == 1 and not listed[0].whole;
    try {
        f.read("half", 0, 4);
        assert False, "read a file not finished";
    } except LookupError {}
}

test "every lists each file in the order they were begun" {
    f = opened();
    sent(f, "one", b"1");
    f.begin("two", "text/plain");
    sent(f, "three", b"333");
    assert [(k.id, k.whole) for k in f.every()] == [("one", True), ("two", False), ("three", True)];
}

test "a piece sent twice is written once, and one at another offset is ignored" {
    f = opened();
    f.begin("d", "text/plain");
    assert f.append("d", 0, b"abcd") == 4;
    assert f.append("d", 0, b"abcd") == 4;
    assert f.append("d", 8, b"zz") == 4;
    assert f.append("d", 4, b"") == 4;
    assert f.append("d", 4, b"ef") == 6;
    f.finish("d");
    assert f.read("d", 0, 100) == b"abcdef";
}

test "an empty file is whole once finished" {
    f = opened();
    k = sent(f, "e", b"");
    assert k.size == 0 and k.whole;
    assert f.read("e", 0, 10) == b"";
}

test "begin refuses an id that is kept already" {
    f = opened();
    f.begin("x", "text/plain");
    try {
        f.begin("x", "text/plain");
        assert False, "began twice";
    } except ValueError {}
}

test "append and finish refuse a file that is not being written" {
    f = opened();
    try {
        f.append("none", 0, b"a");
        assert False, "appended to nothing";
    } except LookupError {}
    sent(f, "w", b"ab");
    try {
        f.append("w", 2, b"c");
        assert False, "appended to a whole file";
    } except LookupError {}
    try {
        f.finish("none");
        assert False, "finished nothing";
    } except LookupError {}
    assert f.finish("w").whole;
}

test "stat says what is kept, and None for what is not" {
    f = opened();
    assert f.stat("nope") is None;
    sent(f, "s", b"abc", "image/x-test");
    k = f.stat("s");
    assert k is not None and k.size == 3 and k.ctype == "image/x-test" and k.whole and k.made > 0;
}

test "drop takes out the file and its bytes" {
    f = opened();
    sent(f, "a", b"aaaaaaaa");
    sent(f, "b", b"b");
    f.drop(["a", "missing"]);
    assert f.stat("a") is None and f.stat("b") is not None;
    db = sqlite3.connect(in_dir("sqlshare.db"));
    n = 0;
    for r in db.execute("select count(*) from sf_pieces where id = 'a'") {
        n = int(r[0]);
    }
    db.close();
    assert n == 0;
    try {
        f.read("a", 0, 1);
        assert False, "read a dropped file";
    } except LookupError {}
}

test "two plugins on one file see each other's files" {
    a = opened();
    b = opened();
    a.begin("x", "text/plain");
    b.append("x", 0, b"abcd");
    a.append("x", 4, b"e");
    b.finish("x");
    assert a.read("x", 0, 10) == b"abcde";
    assert [k.id for k in b.every()] == ["x"];
}

def content_of(id: str) -> bytes {
    return (id + ";").encode() * 7;
}

test "worker: sends five files to the file FILES_WORKER_DB names" {
    p = os.environ.get("FILES_WORKER_DB", "");
    if p != "" {
        f = SharedFiles(path=p, piece_bytes=4, busy_ms=60000);
        f.open(TestHost());
        for j in range(5) {
            id = f"p{os.getpid()}-{j}";
            sent(f, id, content_of(id));
        }
    }
}

test "files written by several processes at once are all whole" {
    p = in_dir("shared.db");
    opened(path=p);
    env: dict[str, str] = dict(os.environ);
    env["FILES_WORKER_DB"] = p;
    started = [
        subprocess.Popen(
            [sys.argv[0], "--test", "worker: sends five files to the file FILES_WORKER_DB names"],
            env=env,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            text=True,
        )
        for i in range(4)
    ];
    for w in started {
        (out, err) = w.communicate();
        assert w.returncode == 0, f"a worker failed: {out}";
    }
    f = opened(path=p);
    listed = [k for k in f.every()];
    assert len(listed) == 20, str(len(listed));
    for k in listed {
        assert k.whole and f.read(k.id, 0, 1000) == content_of(k.id), k.id;
    }
}

test "a piece setting out of range is refused as it opens" {
    for n in [0, 16777217] {
        try {
            SharedFiles(piece_bytes=n).open(TestHost());
            assert False, f"opened with {n}";
        } except ValueError {}
    }
}

test "the files and the limits plugin's parts share one file" {
    opened();
    db = sqlite3.connect(in_dir("sqlshare.db"));
    db.execute(
        "create table if not exists sqlshare_parts (part text primary key, version integer not "
        "null)",
    );
    db.execute("insert into sqlshare_parts (part, version) values ('shared_limits', 1)");
    db.commit();
    db.close();
    f = opened();
    sent(f, "z", b"z");
    db = sqlite3.connect(in_dir("sqlshare.db"));
    parts = [str(r[0]) for r in db.execute("select part from sqlshare_parts order by part")];
    db.close();
    assert parts == ["shared_files", "shared_limits"];
}
