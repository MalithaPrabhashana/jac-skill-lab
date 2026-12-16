import os;

def fresh_garden(name: str) -> str {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], name);
    if os.path.exists(path) {
        os.remove(path);
    }
    return path;
}

test "help explains the program and each command" {
    path = fresh_garden("help.json");
    assert run_cli(["--help"], path) == 0;
    for command in ["beds", "plant", "water", "harvest", "fits", "neighbours", "affected", "chat"] {
        assert run_cli([command, "--help"], path) == 0, command;
    }
    assert not os.path.exists(path);
}

test "a wrong command line ends with status 2" {
    path = fresh_garden("argv.json");
    assert run_cli([], path) == 2;
    assert run_cli(["dig"], path) == 2;
    assert run_cli(["add-bed", "bed 1"], path) == 2;
    assert run_cli(["add-bed", "bed 1", "lots"], path) == 2;
    assert run_cli(["add-bed", "bed 1", "0"], path) == 2;
    assert run_cli(["add-pair", "basil", "loves", "tomato"], path) == 2;
    assert run_cli(["water", "--on", "someday"], path) == 2;
}

test "a wrong name ends with status 1" {
    path = fresh_garden("names.json");
    assert run_cli(["add-bed", "bed 1", "4"], path) == 0;
    assert run_cli(["bed", "bed 7"], path) == 1;
    assert run_cli(["plant", "bed 7", "tomato"], path) == 1;
    assert run_cli(["plant", "bed 1", "kale"], path) == 1;
    assert run_cli(["neighbours", "kale"], path) == 1;
    assert run_cli(["fits", "bed 7"], path) == 1;
    assert run_cli(["affected", "kale"], path) == 1;
    assert run_cli(["watered", "bed 7"], path) == 1;
    assert run_cli(["unplant", "bed 1", "tomato"], path) == 1;
}

test "the garden is kept between runs" {
    path = fresh_garden("kept.json");
    assert run_cli(["add-bed", "bed 2", "6"], path) == 0;
    assert run_cli(["plant", "2", "tomatoes", "3", "--on", "2026-12-01"], path) == 0;
    assert run_cli(["add-plant", "kale", "3", "55"], path) == 0;
    assert run_cli(["add-pair", "kale", "harms", "tomato"], path) == 0;
    assert os.path.exists(path);
    load(path);
    b = find_bed("bed 2");
    assert b.room == 6;
    assert show_bed("bed 2") == "bed 2: 3 of 6 planted\n  3 tomato, planted 2026-12-01";
    assert find_plant("kale").harvest_after == 55;
}

test "planting next to a harmful plant needs --anyway" {
    path = fresh_garden("harm.json");
    run_cli(["add-bed", "bed 1", "6"], path);
    assert run_cli(["plant", "bed 1", "tomato", "2"], path) == 0;
    assert run_cli(["plant", "bed 1", "fennel"], path) == 1;
    load(path);
    assert "fennel" not in show_bed("bed 1");
    assert run_cli(["plant", "bed 1", "fennel", "--anyway"], path) == 0;
    load(path);
    assert "1 fennel" in show_bed("bed 1");
}

test "a full bed refuses more" {
    path = fresh_garden("full.json");
    run_cli(["add-bed", "bed 1", "2"], path);
    assert run_cli(["plant", "bed 1", "lettuce", "2"], path) == 0;
    assert run_cli(["plant", "bed 1", "radish"], path) == 1;
}

test "every command that reads works on a garden" {
    path = fresh_garden("reads.json");
    run_cli(["add-bed", "bed 1", "10"], path);
    run_cli(["plant", "bed 1", "squash", "2", "--on", "2026-10-01"], path);
    run_cli(["plant", "bed 1", "corn", "4", "--on", "2026-09-01"], path);
    run_cli(["watered", "bed 1", "--on", "2026-12-14"], path);
    for argv in [
        ["beds"],
        ["bed", "1"],
        ["plants"],
        ["pairs"],
        ["pairs", "basil"],
        ["plantings"],
        ["water", "--on", "2026-12-15"],
        ["harvest"],
        ["fits", "bed 1"],
        ["neighbours", "basil"],
        ["affected", "squash"],
        ["affected", "squash", "--bed", "bed 1"],
    ] {
        assert run_cli(argv, path) == 0, " ".join(argv);
    }
}

test "removing plants and beds" {
    path = fresh_garden("remove.json");
    run_cli(["add-bed", "bed 1", "10"], path);
    run_cli(["plant", "bed 1", "corn", "4"], path);
    assert run_cli(["unplant", "bed 1", "corn", "--count", "3"], path) == 0;
    load(path);
    assert "bed 1: 1 of 10 planted" in show_bed("bed 1");
    assert run_cli(["remove-bed", "bed 1"], path) == 0;
    assert run_cli(["bed", "bed 1"], path) == 1;
}
