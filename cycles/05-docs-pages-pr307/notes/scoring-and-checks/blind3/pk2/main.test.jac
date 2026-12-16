def folder_for(tag: str) -> str {
    folder = os.path.join(os.environ["NEOJAC_TEST_DIR"], "cli-" + tag);
    if os.path.exists(folder) {
        for f in os.listdir(folder) {
            os.remove(os.path.join(folder, f));
        }
    } else {
        os.makedirs(folder);
    }
    return folder;
}

test "a command that works exits 0, and the garden is kept between runs" {
    home = folder_for("keep");
    assert run(["add-bed", "bed 2", "--room", "6"], home) == 0;
    assert run(["plant", "bed 2", "tomatoes", "3", "--on", "2026-04-01"], home) == 0;
    assert run(["add-plant", "kale", "--water", "3", "--harvest", "55"], home) == 0;
    assert run(["add-pair", "kale", "harms", "tomato"], home) == 0;
    assert run(["beds"], home) == 0;
    assert "3 tomato (planted 2026-04-01)" in beds_text();
    assert run(["--today", "2026-04-05", "water"], home) == 0;
    assert run(["watered", "bed 2"], home) == 0;
    assert run(["harvest"], home) == 0;
    assert run(["fits", "bed 2"], home) == 0;
    assert run(["affected", "tomato"], home) == 0;
    assert run(["plants"], home) == 0;
    assert run(["pairs"], home) == 0;
    assert "kale harms tomato" in pairs_text();
    assert run(["remove", "bed 2", "tomato", "--count", "1"], home) == 0;
    assert "2 tomato" in beds_text();
    assert run(["remove-bed", "bed 2"], home) == 0;
    assert beds_text() == "No beds yet.";
}

test "a wrong name exits 1, and changes nothing" {
    home = folder_for("names");
    assert run(["add-bed", "A", "--room", "2"], home) == 0;
    for argv in [
        ["plant", "Z", "tomato"],
        ["plant", "A", "triffid"],
        ["fits", "Z"],
        ["watered", "Z"],
        ["affected", "corn"],
        ["remove", "A", "tomato"],
        ["remove-bed", "Z"],
        ["add-pair", "kale", "helps", "tomato"],
    ] {
        assert run(argv, home) == 1, f"{argv} did not exit 1";
    }
    assert beds_text() == "A: 0 of 2 places used";
}

test "a refused change exits 1: no room, a harmful neighbour, a duplicate" {
    home = folder_for("refused");
    assert run(["add-bed", "A", "--room", "2"], home) == 0;
    assert run(["plant", "A", "tomato", "2"], home) == 0;
    assert run(["plant", "A", "basil"], home) == 1;
    assert run(["add-bed", "B", "--room", "4"], home) == 0;
    assert run(["add-bed", "B", "--room", "4"], home) == 1;
    assert run(["plant", "B", "tomato"], home) == 0;
    assert run(["plant", "B", "potato"], home) == 1;
    assert "potato" not in beds_text();
    assert run(["plant", "B", "potato", "--anyway"], home) == 0;
    assert "1 potato" in beds_text();
}

test "a wrong command line exits 2" {
    home = folder_for("usage");
    for argv in [
        [],
        ["frobnicate"],
        ["plant"],
        ["plant", "A", "tomato", "many"],
        ["add-bed", "A"],
        ["add-pair", "basil", "loves", "tomato"],
        ["--today", "someday", "water"],
        ["beds", "--colour"],
    ] {
        assert run(argv, home) == 2, f"{argv} did not exit 2";
    }
    assert run(["add-bed", "A", "--room", "2"], home) == 0;
    assert run(["plant", "A", "tomato", "--on", "May"], home) == 2;
    assert not os.path.exists(os.path.join(folder_for("usage-none"), "plotkeeper.json"));
}

test "--help explains plotkeeper and each command, and exits 0" {
    home = folder_for("help");
    assert run(["--help"], home) == 0;
    for name in [
        "beds",
        "add-bed",
        "remove-bed",
        "plants",
        "add-plant",
        "pairs",
        "add-pair",
        "plant",
        "remove",
        "water",
        "watered",
        "harvest",
        "fits",
        "affected",
        "chat",
    ] {
        assert run([name, "--help"], home) == 0, f"{name} --help";
    }
    assert "plotkeeper.json" in parser().format_help();
}
