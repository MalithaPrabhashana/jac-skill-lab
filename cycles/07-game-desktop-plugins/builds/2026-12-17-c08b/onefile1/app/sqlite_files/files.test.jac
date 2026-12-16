import os;
import from common.contract { Secret }

obj TestHost(Host) {
    def data_dir -> str {
        return os.environ["NEOJAC_TEST_DIR"];
    }

    def upgraded(what: str) {}

    def secret(s: Secret) -> str {
        return "";
    }
}

def opened(path: str = "", piece_size: int = 4) -> SqliteFiles {
    f = SqliteFiles(path=path, piece_size=piece_size);
    f.open(TestHost());
    return f;
}

def put(f: SqliteFiles, id: str, data: bytes) -> Kept {
    f.begin(id, "text/plain");
    at = 0;
    while at < len(data) {
        at = f.append(id, at, data[at:at + f.piece()]);
    }
    return f.finish(id);
}

def ids_of(f: SqliteFiles) -> list[str] {
    return [k.id for k in f.every()];
}

def child_errors -> list[str] {
    d = os.environ["NEOJAC_TEST_DIR"];
    said: list[str] = [];
    for n in sorted(os.listdir(d)) {
        if n.endswith(".err") {
            with open(os.path.join(d, n)) as f {
                said.append(f.read());
            }
        }
    }
    return said;
}

test "the file is shared.db in the data directory unless path says" {
    d = os.environ["NEOJAC_TEST_DIR"];
    assert opened().kept_as() == os.path.join(d, "shared.db");
    assert opened("/" + d.strip("/") + "/b/f.db").kept_as() == os.path.join(d, "b", "f.db");
    assert opened().piece() == 4;
    assert SqliteFiles().piece_size == 1048576;
}

test "a piece size past what a request carries is refused" {
    refused = False;
    try {
        opened(piece_size=16777217);
    } except ValueError {
        refused = True;
    }
    assert refused;
}

test "a file written in pieces reads back whole" {
    f = opened();
    k = put(f, "a1", b"hello, shared world");
    assert k.id == "a1" and k.size == 19 and k.ctype == "text/plain" and k.whole;
    assert f.read("a1", 0, 100) == b"hello, shared world";
    assert f.stat("a1").size == 19;
}

test "a range is read across pieces" {
    f = opened();
    put(f, "a1", b"0123456789abcdef");
    assert f.read("a1", 3, 7) == b"3456789";
    assert f.read("a1", 14, 10) == b"ef";
    assert f.read("a1", 16, 10) == b"";
    assert f.read("a1", 2, 0) == b"";
}

test "a file begun and not finished is not whole, and cannot be read" {
    f = opened();
    f.begin("b1", "text/plain");
    assert f.append("b1", 0, b"half") == 4;
    k = f.stat("b1");
    assert k is not None and not k.whole and k.size == 4;
    assert [(k.id, k.whole) for k in f.every()] == [("b1", False)];
    refused = False;
    try {
        f.read("b1", 0, 4);
    } except LookupError {
        refused = True;
    }
    assert refused;
}

test "a piece at the wrong offset, or sent twice, is not written" {
    f = opened();
    f.begin("c1", "text/plain");
    assert f.append("c1", 0, b"abcd") == 4;
    assert f.append("c1", 0, b"abcd") == 4;
    assert f.append("c1", 8, b"ijkl") == 4;
    assert f.append("c1", 4, b"") == 4;
    assert f.append("c1", 4, b"ef") == 6;
    assert f.finish("c1").size == 6;
    assert f.finish("c1").whole;
    assert f.read("c1", 0, 10) == b"abcdef";
}

test "a file begun twice, or written once whole, is refused" {
    f = opened();
    put(f, "d1", b"x");
    begun = False;
    try {
        f.begin("d1", "text/plain");
    } except ValueError {
        begun = True;
    }
    appended = False;
    try {
        f.append("d1", 1, b"y");
    } except LookupError {
        appended = True;
    }
    unknown = False;
    try {
        f.finish("nope");
    } except LookupError {
        unknown = True;
    }
    assert begun and appended and unknown;
    assert f.stat("nope") is None;
}

test "dropped files are gone, bytes and all" {
    f = opened();
    put(f, "e1", b"first");
    put(f, "e2", b"second");
    f.drop(["e1", "unknown"]);
    assert ids_of(f) == ["e2"];
    assert f.stat("e1") is None;
    assert f.opened().rows("select count(*) from file_pieces where id = 'e1'")[0][0] == 0;
}

test "two plugins on one file see each other's files" {
    a = opened();
    b = opened();
    a.begin("f1", "text/plain");
    assert b.append("f1", 0, b"from") == 4;
    assert a.append("f1", 4, b" b") == 6;
    assert not a.stat("f1").whole;
    b.finish("f1");
    assert a.read("f1", 0, 10) == b"from b";
    assert ids_of(b) == ["f1"];
}

test "processes writing files at once each keep theirs whole" {
    kids: list[int] = [];
    for i in range(4) {
        pid = os.fork();
        if pid == 0 {
            try {
                f = opened();
                for j in range(5) {
                    put(f, f"p{i}-{j}", (f"process {i} file {j} " * 10).encode());
                }
            } except Exception as e {
                with open(os.path.join(os.environ["NEOJAC_TEST_DIR"], f"child{i}.err"), "w") as w {
                    w.write(f"{type(e).__name__}: {e}");
                }
                os._exit(1);
            }
            os._exit(0);
        }
        kids.append(pid);
    }
    for pid in kids {
        (got, status) = os.waitpid(pid, 0);
        assert os.waitstatus_to_exitcode(status) == 0, f"a process failed: {child_errors()}";
    }
    f = opened();
    kept = list(f.every());
    assert len(kept) == 20;
    assert all([k.whole for k in kept]);
    assert f.read("p3-4", 0, 1000) == ("process 3 file 4 " * 10).encode();
}
