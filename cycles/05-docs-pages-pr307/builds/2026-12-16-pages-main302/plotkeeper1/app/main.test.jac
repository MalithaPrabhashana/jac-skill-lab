import os;

def fresh_path(name: str) -> str {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], name);
    if os.path.exists(path) {
        os.remove(path);
    }
    return path;
}

test "commands that work end with status 0 and keep the garden in the file" {
    path = fresh_path("cli-keep.json");
    assert run(["beds"], path) == 0;
    assert not os.path.exists(path), "reading changes nothing";
    assert run(["add-bed", "bed 1", "4"], path) == 0;
    assert run(["plant", "1", "tomatoes", "2", "--date", "2026-05-01"], path) == 0;
    assert run(["add-plant", "kale", "3", "60"], path) == 0;
    assert run(["add-pair", "kale", "helps", "tomato"], path) == 0;
    assert run(["watered", "bed 1", "--date", "2026-05-02"], path) == 0;
    g = load_garden(path);
    bed = list_beds(g)[0];
    assert (bed.name, bed.used, bed.plantings[0].plant, bed.plantings[0].watered)
        == ("bed 1", 2, "tomato", "2026-05-02");
    assert "kale" in [p.name for p in list_plants(g)];
    for cmd in [
        ["plants"],
        ["pairs"],
        ["water"],
        ["harvest"],
        ["fits", "1"],
        ["affected", "kale"],
    ] {
        assert run(cmd, path) == 0, f"{cmd}";
    }
    assert run(["unplant", "1", "tomato", "1"], path) == 0;
    assert list_beds(load_garden(path))[0].used == 1;
    assert run(["remove-bed", "bed 1"], path) == 0;
    assert list_beds(load_garden(path)) == [];
}

test "a wrong name is status 1, and changes nothing" {
    path = fresh_path("cli-names.json");
    assert run(["add-bed", "bed 1", "4"], path) == 0;
    assert run(["plant", "bed 9", "tomato"], path) == 1;
    assert run(["plant", "bed 1", "kale"], path) == 1;
    assert run(["add-bed", "bed 1", "2"], path) == 1;
    assert run(["affected", "kale"], path) == 1;
    assert run(["fits", "nowhere"], path) == 1;
    assert run(["unplant", "bed 1", "tomato"], path) == 1;
    assert list_beds(load_garden(path))[0].used == 0;
}

test "a wrong command line is status 2" {
    path = fresh_path("cli-usage.json");
    assert run([], path) == 2;
    assert run(["frobnicate"], path) == 2;
    assert run(["add-bed", "bed 1"], path) == 2;
    assert run(["add-bed", "bed 1", "four"], path) == 2;
    assert run(["add-bed", "bed 1", "0"], path) == 2;
    assert run(["add-pair", "basil", "loves", "tomato"], path) == 2;
    assert run(["water", "--date", "2026-02-30"], path) == 2;
    assert run(["beds", "--colour"], path) == 2;
    assert not os.path.exists(path);
}

test "--help explains the program and each command, with status 0" {
    path = fresh_path("cli-help.json");
    assert run(["--help"], path) == 0;
    for cmd in [
        "beds",
        "add-bed",
        "remove-bed",
        "plants",
        "add-plant",
        "pairs",
        "add-pair",
        "plant",
        "unplant",
        "watered",
        "water",
        "harvest",
        "fits",
        "affected",
        "chat",
    ] {
        assert run([cmd, "--help"], path) == 0, cmd;
    }
    help = build_parser().format_help();
    assert "Exit status" in help and "plotkeeper.json" in help;
}

test "a refused change is status 3: no room, or a harmful neighbour without --yes" {
    path = fresh_path("cli-refused.json");
    assert run(["add-bed", "bed 1", "3"], path) == 0;
    assert run(["plant", "1", "tomato", "2"], path) == 0;
    assert run(["plant", "1", "basil", "2"], path) == 3;
    assert run(["plant", "1", "potato"], path) == 3;
    assert list_beds(load_garden(path))[0].used == 2;
    assert run(["plant", "1", "potato", "--yes"], path) == 0;
    assert list_beds(load_garden(path))[0].used == 3;
}
