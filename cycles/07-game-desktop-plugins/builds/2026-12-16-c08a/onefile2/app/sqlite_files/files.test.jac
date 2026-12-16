import os;
import subprocess;
import sys;
import from common.contract { Secret }

obj TestHost(Host) {
    has dir: str;

    def data_dir -> str {
        return self.dir;
    }

    def upgraded(what: str) {}

    def secret(s: Secret) -> str {
        return "";
    }
}

def test_dir -> str {
    return os.environ["NEOJAC_TEST_DIR"];
}

def opened(piece_bytes: int = 5, path: str = "shared.db") -> SqliteFiles {
    files = SqliteFiles(path=path, piece_bytes=piece_bytes);
    files.open(TestHost(dir=test_dir()));
    return files;
}

def send(files: SqliteFiles, id: str, data: bytes) -> int {
    size = 0;
    step = files.piece();
    for at in range(0, len(data), step) {
        size = files.append(id, at, data[at:at + step]);
    }
    return size;
}

glob TEXT: bytes = b"hello, shared files!";

glob RACE: bytes = b"0123456789" * 30;

with entry {
    if "SQLITE_FILES_WORKER" in os.environ {
        code = 0;
        try {
            send(opened(), "race", RACE);
        } except Exception as e {
            print(f"{type(e).__name__}: {e}", flush=True);
            code = 1;
        }
        os._exit(code);
    }
}

test "a file sent in pieces reads back whole, and in any range" {
    files = opened();
    assert files.piece() == 5;
    files.begin("a1", "text/plain");
    assert send(files, "a1", TEXT) == len(TEXT);
    k = files.finish("a1");
    assert k.id == "a1" and k.size == len(TEXT) and k.ctype == "text/plain" and k.whole;
    assert files.read("a1", 0, 1000) == TEXT;
    assert files.read("a1", 3, 9) == TEXT[3:12];
    assert files.read("a1", 7, 1) == TEXT[7:8];
    assert files.read("a1", 15, 100) == TEXT[15:];
    assert files.read("a1", len(TEXT), 10) == b"";
    assert files.read("a1", 0, 0) == b"";
}

test "each piece is kept as it arrives, before the file is finished" {
    files = opened();
    files.begin("p1", "application/octet-stream");
    files.append("p1", 0, b"abcde");
    files.append("p1", 5, b"fghij");
    rows = files.kept().rows("SELECT offset, len FROM file_pieces WHERE id = 'p1' ORDER BY offset");
    assert [(r[0], r[1]) for r in rows] == [(0, 5), (5, 5)];
    k = files.stat("p1");
    assert k is not None and k.size == 10;
}

test "a file begun and not finished is not whole: stat and every say so, and it cannot be read" {
    files = opened();
    files.begin("done", "text/plain");
    send(files, "done", b"whole");
    files.finish("done");
    files.begin("half", "text/plain");
    files.append("half", 0, b"part");
    k = files.stat("half");
    assert k is not None and not k.whole and k.size == 4;
    listed = {k.id: k.whole for k in files.every()};
    assert listed == {"done": True, "half": False};
    try {
        files.read("half", 0, 10);
        assert False, "read a file that is not whole";
    } except LookupError {}
}

test "a piece sent twice is written once, and a piece out of place is not written" {
    files = opened();
    files.begin("t", "text/plain");
    assert files.append("t", 0, b"abcde") == 5;
    assert files.append("t", 0, b"abcde") == 5;
    assert files.append("t", 10, b"zzz") == 5;
    assert files.append("t", 5, b"") == 5;
    assert files.append("t", 5, b"fg") == 7;
    files.finish("t");
    assert files.read("t", 0, 100) == b"abcdefg";
}

test "what is refused: a second begin, a piece after the end, a file that is not there" {
    files = opened();
    files.begin("r", "text/plain");
    try {
        files.begin("r", "text/plain");
        assert False, "begun twice";
    } except ValueError {}
    files.append("r", 0, b"x");
    files.finish("r");
    assert files.finish("r").size == 1;
    try {
        files.append("r", 1, b"y");
        assert False, "appended after finish";
    } except LookupError {}
    try {
        files.append("nope", 0, b"y");
        assert False, "appended to nothing";
    } except LookupError {}
    try {
        files.finish("nope");
        assert False, "finished nothing";
    } except LookupError {}
    assert files.stat("nope") is None;
}

test "a dropped file is gone, its pieces with it" {
    files = opened();
    files.begin("d", "text/plain");
    send(files, "d", TEXT);
    files.finish("d");
    files.drop(["d", "never"]);
    assert files.stat("d") is None;
    assert files.kept().rows("SELECT count(*) FROM file_pieces")[0][0] == 0;
    assert len([k for k in files.every()]) == 0;
}

test "two plugins opened on one file see each other's files" {
    first = opened();
    second = opened();
    first.begin("s", "text/plain");
    send(second, "s", TEXT);
    first.finish("s");
    assert second.read("s", 0, 100) == TEXT;
    assert [k.id for k in second.every()] == ["s"];
    assert first.kept_as() == os.path.join(test_dir(), "shared.db");
}

test "processes sending the same pieces at once write each once" {
    files = opened();
    files.begin("race", "application/octet-stream");
    env = os.environ.copy();
    env["SQLITE_FILES_WORKER"] = "race";
    started = [
        subprocess.Popen(
            [sys.executable] + sys.argv[1:], env=env, stdout=subprocess.PIPE, text=True
        )
        for i in range(4)
    ];
    for p in started {
        (out, _) = p.communicate();
        assert p.returncode == 0, f"a worker failed: {out}";
    }
    k = files.finish("race");
    assert k.size == len(RACE);
    assert files.read("race", 0, 1000) == RACE;
    assert files.kept().rows("SELECT count(*) FROM file_pieces WHERE id = 'race'")[0][0] == 60;
}

test "a piece size the transport cannot carry is refused as the plugin opens" {
    try {
        opened(piece_bytes=0);
        assert False, "opened with piece_bytes 0";
    } except ValueError {}
    assert opened(piece_bytes=16777216).piece() == 16777216;
}
