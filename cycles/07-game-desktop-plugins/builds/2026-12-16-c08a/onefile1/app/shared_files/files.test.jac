import os;
import threading;
import from common.contract { DataError, Host, Secret }
import from files.contract { Kept }

obj ScratchHost(Host) {
    def data_dir -> str {
        return os.environ["NEOJAC_TEST_DIR"];
    }

    def upgraded(what: str) {}

    def secret(s: Secret) -> str {
        return "";
    }
}

def opened(piece_bytes: int = 4, path: str = "shared.db") -> SharedFiles {
    f = SharedFiles(path=path, piece_bytes=piece_bytes);
    f.open(ScratchHost());
    return f;
}

def sent(f: SharedFiles, id: str, data: bytes, ctype: str = "text/plain") -> Kept {
    f.begin(id, ctype);
    at = 0;
    while at < len(data) {
        at = f.append(id, at, data[at:at + f.piece()]);
    }
    return f.finish(id);
}

def upload(path: str, id: str, data: bytes) {
    f = opened(3, path);
    sent(f, id, data);
}

test "the settings have defaults: the file is shared.db in the app's data directory" {
    f = SharedFiles();
    assert f.path == "shared.db";
    assert f.piece_bytes == 1048576;
    f.open(ScratchHost());
    assert f.kept_as() == os.path.join(os.environ["NEOJAC_TEST_DIR"], "shared.db");
    assert os.path.exists(f.kept_as());
    assert f.piece() == 1048576;
}

test "a piece size it can't take is refused as it opens" {
    for size in [0, 16777217] {
        try {
            opened(size);
            assert False, "opened";
        } except DataError as e {
            assert "piece_bytes" in str(e);
        }
    }
}

test "a file sent in pieces is read back whole and in ranges" {
    f = opened();
    k = sent(f, "a1", b"hello, shared world");
    assert k.id == "a1" and k.size == 19 and k.ctype == "text/plain" and k.whole;
    assert f.read("a1", 0, 100) == b"hello, shared world";
    assert f.read("a1", 3, 6) == b"lo, sh";
    assert f.read("a1", 7, 4) == b"shar";
    assert f.read("a1", 18, 10) == b"d";
    assert f.read("a1", 19, 10) == b"";
    assert f.read("a1", 0, 0) == b"";
    assert int(f.kept().one("SELECT count(*) FROM file_pieces WHERE id = 'a1'")[0]) == 5;
}

test "an empty file is whole and reads nothing" {
    f = opened();
    k = sent(f, "e", b"");
    assert k.size == 0 and k.whole;
    assert f.read("e", 0, 10) == b"";
}

test "a file begun and not finished is not listed as whole, and can't be read" {
    f = opened();
    f.begin("half", "image/png");
    assert f.append("half", 0, b"\x89PNG") == 4;
    k = f.stat("half");
    assert k is not None and not k.whole and k.size == 4 and k.ctype == "image/png";
    listed = [x for x in f.every() if x.id == "half"];
    assert len(listed) == 1 and not listed[0].whole;
    try {
        f.read("half", 0, 4);
        assert False, "read a file that is not whole";
    } except LookupError {}
}

test "a piece sent twice is written once, and one at the wrong place is not written" {
    f = opened();
    f.begin("p", "text/plain");
    assert f.append("p", 0, b"abcd") == 4;
    assert f.append("p", 0, b"abcd") == 4;
    assert f.append("p", 8, b"zzzz") == 4;
    assert f.append("p", 4, b"") == 4;
    assert f.append("p", 4, b"ef") == 6;
    f.finish("p");
    assert f.read("p", 0, 100) == b"abcdef";
}

test "finishing twice gives the same record" {
    f = opened();
    first = sent(f, "twice", b"abc");
    again = f.finish("twice");
    assert again.size == first.size and again.whole and again.made == first.made;
}

test "what can't be done is refused" {
    f = opened();
    sent(f, "done", b"abc");
    try {
        f.begin("done", "text/plain");
        assert False, "began twice";
    } except ValueError {}
    try {
        f.append("done", 3, b"d");
        assert False, "appended to a whole file";
    } except LookupError {}
    try {
        f.append("nothing", 0, b"d");
        assert False, "appended to no file";
    } except LookupError {}
    try {
        f.finish("nothing");
        assert False, "finished no file";
    } except LookupError {}
    try {
        f.read("nothing", 0, 1);
        assert False, "read no file";
    } except LookupError {}
    assert f.stat("nothing") is None;
}

test "a dropped file is gone, its pieces with it" {
    f = opened();
    sent(f, "x", b"0123456789");
    sent(f, "y", b"keep");
    f.drop(["x", "nothing"]);
    assert f.stat("x") is None;
    assert f.stat("y") is not None;
    assert int(f.kept().one("SELECT count(*) FROM file_pieces WHERE id = 'x'")[0]) == 0;
    assert [k.id for k in f.every()] == ["y"];
}

test "two plugins on one file see each other's files, and may share one upload" {
    first = opened();
    second = opened();
    sent(first, "mine", b"from the first");
    assert second.read("mine", 0, 100) == b"from the first";
    second.begin("both", "text/plain");
    at = first.append("both", 0, b"one ");
    at = second.append("both", at, b"two ");
    at = first.append("both", at, b"tri");
    assert second.stat("both").whole == False;
    k = second.finish("both");
    assert k.size == 11;
    assert first.read("both", 0, 100) == b"one two tri";
    assert sorted([k.id for k in first.every()]) == ["both", "mine"];
}

test "files and limits share the one file" {
    f = opened();
    tables = [
        str(r[0])
        for r in f.kept().rows("SELECT name FROM sqlite_master WHERE type = 'table' ORDER BY name")
    ];
    assert tables == ["file_pieces", "files", "limit_uses"];
}

test "connections uploading at once each keep their file whole" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "race.db");
    body = b"the same few bytes, again and again. " * 20;
    workers = [threading.Thread(target=lambda { upload(path, f"t{i}", body); }) for i in range(4)];
    for w in workers {
        w.start();
    }
    for w in workers {
        w.join();
    }
    f = opened(3, path);
    for i in range(4) {
        assert f.read(f"t{i}", 0, 10000) == body;
    }
}
