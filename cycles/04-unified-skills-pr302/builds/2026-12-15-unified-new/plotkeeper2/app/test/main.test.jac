import io;
import os;

obj Result {
    has status: int,
        out: str,
        err: str;
}

glob started: bool = False;

def garden_file -> str {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "plotkeeper.json");
    if not started {
        started = True;
        if os.path.exists(path) {
            os.remove(path);
        }
    }
    return path;
}

def cli(line: str) -> Result {
    os.environ["PLOTKEEPER_TODAY"] = "2026-12-15";
    out = io.StringIO();
    err = io.StringIO();
    sys.stdout = out;
    sys.stderr = err;
    try {
        status = run(line.split("|"), garden_file());
    } finally {
        sys.stdout = sys.__stdout__;
        sys.stderr = sys.__stderr__;
    }
    return Result(status=status, out=out.getvalue(), err=err.getvalue());
}

def ok(line: str) -> str {
    r = cli(line);
    assert r.status == 0, f"{line}: status {r.status}: {r.err}";
    return r.out;
}

test "help explains the program and each command, status 0" {
    r = cli("--help");
    assert r.status == 0 and "Plotkeeper keeps track" in r.out and "affected" in r.out;
    for cmd in [
        "beds",
        "add-bed",
        "plant",
        "remove",
        "water",
        "harvest",
        "fits",
        "affected",
        "chat",
        "relate",
    ] {
        h = cli(f"{cmd}|--help");
        assert h.status == 0, cmd;
        assert h.out.startswith(f"usage: plotkeeper {cmd}"), cmd;
        assert "exit status" in h.out, cmd;
    }
}

test "a wrong command line exits 2" {
    for line in [
        "",
        "frob",
        "plant",
        "plant|tomato",
        "add-bed|b|many",
        "add-bed|b|0",
        "plant|tomato|b|--date|soon",
        "relate|a|likes|b",
        "water|--date|x",
    ] {
        r = cli(line);
        assert r.status == 2, f"{line!r} gave {r.status}";
        assert "usage:" in r.err, line;
    }
}

test "a wrong name exits 1 and changes nothing" {
    ok("add-bed|bed 1|4");
    for line in [
        "plant|tomato|bed 9",
        "plant|kale|bed 1",
        "remove|tomato|bed 1",
        "fits|nowhere",
        "affected|basil",
        "remove-bed|bed 7",
        "relate|kale|helps|tomato",
        "watered|bed 3",
    ] {
        r = cli(line);
        assert r.status == 1, f"{line} gave {r.status}";
        assert r.err.startswith("plotkeeper: "), line;
    }
    assert "0 of 4 places used" in ok("beds");
}

test "the garden is kept between runs in the folder's file" {
    assert "No beds yet." in ok("beds");
    ok("add-bed|bed 2|8");
    ok("plant|tomatoes|2|-n|3|--date|2026-12-01");
    assert os.path.exists(garden_file());
    out = ok("beds");
    assert "bed 2: 3 of 8 places used" in out;
    assert "#1 3 tomato in bed 2, planted 2026-12-01" in out;
    ok("add-plant|kale|--water-every|3|--harvest-after|60");
    ok("relate|kale|helps|tomato");
    assert "kale helps tomato" in ok("pairs");
    assert "kale" in ok("plants");
}

test "planting next to a harmful plant is refused without --yes" {
    ok("add-bed|b|10");
    ok("plant|potato|b");
    r = cli("plant|tomato|b");
    assert r.status == 1 and "harm each other" in r.err and "--yes" in r.err;
    assert "1 of 10" in ok("beds");
    assert "Planted" in ok("plant|tomato|b|--yes");
    assert "2 of 10" in ok("beds");
}

test "a full bed refuses more" {
    ok("add-bed|small|2");
    ok("plant|lettuce|small|-n|2");
    r = cli("plant|radish|small");
    assert r.status == 1 and "room for 0 more" in r.err;
}

test "remove and watered change only what they name" {
    ok("add-bed|b|10");
    ok("plant|carrot|b|-n|3|--date|2026-12-01");
    ok("plant|basil|b|--date|2026-12-01");
    assert "Removed 2 carrot from b." in ok("remove|carrots|b|-n|2");
    out = ok("watered|b|basil|--date|2026-12-14");
    assert "basil" in out and "carrot" not in out;
    beds_out = ok("beds");
    assert "1 carrot in b, planted 2026-12-01\n" in beds_out;
    assert "basil in b, planted 2026-12-01, watered 2026-12-14" in beds_out;
}

test "what needs water today, and on another day" {
    ok("add-bed|b|10");
    ok("plant|tomato|b|--date|2026-12-13");
    ok("plant|onion|b|--date|2026-12-13");
    ok("plant|basil|b|--date|2026-12-01");
    ok("watered|b|basil|--date|2026-12-14");
    out = ok("water");
    assert "Needs water on 2026-12-15:" in out;
    assert "1 tomato in b" in out;
    assert "onion" not in out and "basil" not in out;
    later = ok("water|--date|2026-12-17");
    assert "onion in b (due since 2026-12-17)" not in later and "1 onion in b" in later;
    assert "basil in b (due since 2026-12-16)" in later;
    assert "Nothing needs water on 2026-12-13." in ok("water|--date|2026-12-13");
}

test "what is ready to harvest" {
    ok("add-bed|b|10");
    ok("plant|radish|b|-n|2|--date|2026-11-01");
    ok("plant|lettuce|b|--date|2026-11-01");
    ok("plant|garlic|b|--date|2026-11-01");
    out = ok("harvest");
    assert "Ready to harvest on 2026-12-15:" in out;
    assert "2 radish in b (ready since 2026-11-26)" in out;
    assert "Ready within a week:" in out and "1 lettuce in b on 2026-12-16" in out;
    assert "garlic" not in out;
    assert "Nothing is ready to harvest" in ok("harvest|--date|2026-11-05");
}

test "what can go in a bed, given what is there" {
    ok("add-bed|b|10");
    ok("plant|basil|b");
    ok("plant|onion|b");
    out = ok("fits|b");
    assert "b has room for 8 more plants (holds basil, onion)." in out;
    good = out.index("Good companions:");
    fine = out.index("Fine (no known effect):");
    avoid = out.index("Avoid:");
    assert good < fine and fine < avoid;
    assert "  tomato - helped by basil" in out[good:fine];
    assert "  carrot - helped by onion; helps onion" in out[good:fine];
    assert "  beans - is harmed by onion" in out[avoid:];
    assert "  garlic\n" in out[fine:avoid];
}

test "if I remove X, what is affected: onward through what each helps, in its bed" {
    ok("add-bed|a|20");
    ok("add-bed|other|20");
    ok("plant|onion|a");
    ok("plant|carrot|a|-n|2");
    ok("plant|tomato|a|-n|3");
    ok("plant|pepper|a");
    ok("plant|carrot|other");
    out = ok("affected|onion");
    assert out.startswith("Removing onion affects 2 plantings:");
    assert "#2 2 carrot in a" in out and "#3 3 tomato in a" in out;
    assert "pepper" not in out and "other" not in out;
    assert "affects nothing" in ok("affected|tomato");
    assert "affects nothing" in ok("affected|carrot|--bed|other");
}

test "a cycle of helpers lists each planting once, never the one removed" {
    ok("add-bed|b|20");
    ok("plant|beans|b|-n|2");
    ok("plant|corn|b");
    ok("plant|squash|b");
    out = ok("affected|squash");
    assert out.startswith("Removing squash affects 2 plantings:");
    assert out.count("corn") == 1 and out.count("beans") == 1;
    assert "squash in b" not in out;
}

test "a long chain is followed however far it goes" {
    ok("add-bed|b|50");
    for i in range(12) {
        ok(f"add-plant|p{i}|--water-every|2|--harvest-after|30");
    }
    for i in range(11) {
        ok(f"relate|p{i}|helps|p{i + 1}");
    }
    ok("relate|p11|helps|p0");
    for i in range(12) {
        ok(f"plant|p{i}|b");
    }
    out = ok("affected|p0");
    assert out.startswith("Removing p0 affects 11 plantings:");
    lines = out.strip().split("\n")[1:];
    assert len(lines) == 11 and len(set(lines)) == 11;
    assert "p11 in b" in out and " p0 in b" not in out;
}
