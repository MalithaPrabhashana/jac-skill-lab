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

test "a file is kept in pieces and read back whole" {
    f = SqliteFiles();
    f.open(TestHost());
    f.begin("abc", "text/plain");
    assert f.append("abc", 0, b"hello ") == 6;
    assert f.append("abc", 6, b"world") == 11;
    k = f.finish("abc");
    assert k.size == 11 and k.whole and k.ctype == "text/plain";
    assert f.read("abc", 0, 100) == b"hello world";
    assert f.read("abc", 6, 3) == b"wor";
    assert f.read("abc", 10, 50) == b"d";
}

test "a piece sent twice is written once" {
    f = SqliteFiles();
    f.open(TestHost());
    f.begin("twice", "text/plain");
    assert f.append("twice", 0, b"hi") == 2;
    assert f.append("twice", 0, b"hi") == 2;
    assert f.append("twice", 2, b"!") == 3;
    f.finish("twice");
    assert f.read("twice", 0, 10) == b"hi!";
}

test "a file begun and not finished is not whole" {
    f = SqliteFiles();
    f.open(TestHost());
    f.begin("half", "text/plain");
    f.append("half", 0, b"partial");
    k = f.stat("half");
    assert k is not None and not k.whole and k.size == 7;
    raised = False;
    try {
        f.read("half", 0, 7);
    } except LookupError {
        raised = True;
    }
    assert raised, "a file not finished was read";
    assert [s.id for s in f.every()].count("half") == 1;
}

test "a read across the boundary of two pieces" {
    f = SqliteFiles();
    f.open(TestHost());
    size = f.piece();
    f.begin("big", "application/octet-stream");
    f.append("big", 0, b"a" * size);
    f.append("big", size, b"bbbbbbbbbb");
    f.finish("big");
    assert f.read("big", size - 2, 5) == b"aabbb";
    assert len(f.read("big", 0, size + 100)) == size + 10;
}

test "an unknown file is None and cannot be appended to" {
    f = SqliteFiles();
    f.open(TestHost());
    assert f.stat("nope") is None;
    raised = False;
    try {
        f.append("nope", 0, b"x");
    } except LookupError {
        raised = True;
    }
    assert raised;
}

test "two instances on one file see each other's files" {
    writer = SqliteFiles();
    writer.open(TestHost());
    reader = SqliteFiles();
    reader.open(TestHost());
    writer.begin("shared", "text/plain");
    writer.append("shared", 0, b"from the first");
    writer.finish("shared");
    assert reader.read("shared", 0, 100) == b"from the first";
    assert reader.stat("shared").size == 14;
}

test "drop takes a file, its pieces and its listing" {
    f = SqliteFiles();
    f.open(TestHost());
    f.begin("gone", "text/plain");
    f.append("gone", 0, b"bye");
    f.finish("gone");
    f.drop(["gone"]);
    assert f.stat("gone") is None;
    assert "gone" not in [k.id for k in f.every()];
}
