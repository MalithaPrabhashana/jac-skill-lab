import os;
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

test "a file is whole only once it is finished" {
    f = SqliteFiles();
    f.open(TestHost());
    f.begin("abc", "text/plain");
    assert f.append("abc", 0, b"hello") == 5;
    k = f.stat("abc");
    assert k is not None and k.size == 5 and not k.whole;
    listed = [x.whole for x in f.every()];
    assert listed == [False];
    try {
        f.read("abc", 0, 5);
        assert False, "an unfinished file was read";
    } except LookupError {}
    done = f.finish("abc");
    assert done.whole and done.size == 5 and done.ctype == "text/plain";
    assert f.read("abc", 0, 100) == b"hello";
    assert f.read("abc", 1, 3) == b"ell";
    assert f.read("abc", 9, 3) == b"";
}

test "a piece sent again is written once, and a gap is not written" {
    f = SqliteFiles();
    f.open(TestHost());
    f.begin("dup", "text/plain");
    assert f.append("dup", 0, b"ab") == 2;
    assert f.append("dup", 0, b"ab") == 2;
    assert f.append("dup", 2, b"cd") == 4;
    assert f.append("dup", 9, b"zz") == 4;
    f.finish("dup");
    assert f.read("dup", 0, 10) == b"abcd";
}

test "a file over one piece reads back across the boundary" {
    f = SqliteFiles();
    f.open(TestHost());
    f.begin("big", "application/octet-stream");
    assert f.piece() == 4194304;
    assert f.append("big", 0, b"a" * 4194304) == 4194304;
    assert f.append("big", 4194304, b"bcd") == 4194307;
    f.finish("big");
    assert f.read("big", 4194302, 5) == b"aabcd";
    assert len(f.read("big", 0, 4194307)) == 4194307;
}

test "a piece larger than the piece size is refused" {
    f = SqliteFiles();
    f.open(TestHost());
    f.begin("long", "text/plain");
    try {
        f.append("long", 0, b"a" * 4194305);
        assert False, "a piece over the size was written";
    } except ValueError {}
}

test "two instances on one file see each other's files" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "files.db");
    a = SqliteFiles(path=path);
    a.open(TestHost());
    b = SqliteFiles(path=path);
    b.open(TestHost());
    a.begin("shared", "text/plain");
    a.append("shared", 0, b"hi");
    a.finish("shared");
    assert b.read("shared", 0, 10) == b"hi";
    assert [x.id for x in b.every()] == ["shared"];
}

test "drop takes a file and its pieces out" {
    f = SqliteFiles();
    f.open(TestHost());
    f.begin("gone", "text/plain");
    f.append("gone", 0, b"bye");
    f.finish("gone");
    f.drop(["gone"]);
    assert f.stat("gone") is None;
    assert [x.id for x in f.every()] == [];
}
