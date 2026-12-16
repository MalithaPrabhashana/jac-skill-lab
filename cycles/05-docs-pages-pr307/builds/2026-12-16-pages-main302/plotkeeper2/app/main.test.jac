import os;

def in_empty_folder {
    folder = os.path.join(os.environ["NEOJAC_TEST_DIR"], "garden");
    os.makedirs(folder, exist_ok=True);
    os.chdir(folder);
    if os.path.exists(GARDEN_FILE) {
        os.remove(GARDEN_FILE);
    }
}

def status_of(argv: list[str]) -> int {
    try {
        return run(argv);
    } except SystemExit as e {
        return int(e.code);
    }
}

test "commands that work exit 0 and are kept in the current folder" {
    in_empty_folder();
    assert status_of(["beds"]) == 0;
    assert status_of(["add-bed", "bed 2", "4"]) == 0;
    assert status_of(["plant", "tomato", "bed 2", "-n", "3", "--on", "2026-05-01"]) == 0;
    assert status_of(["plant", "basil", "bed 2", "--on", "2026-05-01"]) == 0;
    assert os.path.exists("plotkeeper.json");
    open_garden(GARDEN_FILE);
    assert [(plant_of(p).name, p.count) for p in plantings_in(find_bed("bed 2"))] == [
        ("tomato", 3),
        ("basil", 1),
    ];
    for argv in [
        ["--today", "2026-05-04", "water"],
        ["--today", "2026-07-20", "harvest"],
        ["fits", "bed 2"],
        ["affected", "basil"],
        ["pairs", "tomato"],
        ["plants"],
        ["watered", "bed 2", "basil"],
        ["unplant", "basil", "bed 2"],
        ["add-plant", "kale", "--water-every", "3", "--harvest-after", "55"],
        ["add-pair", "kale", "helps", "onion"],
    ] {
        assert status_of(argv) == 0, f"{argv}";
    }
}

test "a wrong name or a refused change exits 1" {
    in_empty_folder();
    run(["add-bed", "bed 1", "2"]);
    run(["plant", "onion", "bed 1"]);
    for argv in [
        ["plant", "tomato", "bed 9"],
        ["plant", "kale", "bed 1"],
        ["fits", "bed 9"],
        ["affected", "kale"],
        ["pairs", "kale"],
        ["watered", "bed 9"],
        ["unplant", "carrot", "bed 1"],
        ["remove-bed", "bed 1"],
        ["plant", "bean", "bed 1"],
        ["plant", "carrot", "bed 1", "-n", "5"],
        ["add-bed", "bed 1", "3"],
    ] {
        assert status_of(argv) == 1, f"{argv}";
    }
    assert status_of(["plant", "bean", "bed 1", "--anyway"]) == 0;
}

test "a wrong command line exits 2" {
    in_empty_folder();
    for argv in [
        [],
        ["frobnicate"],
        ["plant"],
        ["add-bed", "bed 1", "many"],
        ["add-pair", "kale", "loves", "onion"],
        ["--today", "nope", "water"],
        ["plant", "tomato", "bed 1", "--on", "2026-13-01"],
        ["beds", "--colour"],
    ] {
        assert status_of(argv) == 2, f"{argv}";
    }
    assert not os.path.exists(GARDEN_FILE);
}

test "--help explains the program and each command" {
    in_empty_folder();
    assert status_of(["--help"]) == 0;
    assert status_of(["plant", "--help"]) == 0;
    p = build_parser();
    text = p.format_help();
    for cmd in ["beds", "plant", "water", "harvest", "fits", "affected", "chat"] {
        assert cmd in text, cmd;
    }
}
