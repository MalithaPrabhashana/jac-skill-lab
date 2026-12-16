import os;

def in_fresh_folder(name: str) {
    folder = os.path.join(os.environ["NEOJAC_TEST_DIR"], name);
    os.makedirs(folder, exist_ok=True);
    path = os.path.join(folder, "plotkeeper.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    os.chdir(folder);
}

def status_of(argv: list[str]) -> int {
    try {
        return run(argv);
    } except SystemExit as e {
        return int(e.code or 0);
    }
}

test "the garden is kept between runs in the current folder" {
    in_fresh_folder("main-kept");
    assert status_of(["add-bed", "bed 1", "4"]) == 0;
    assert status_of(["plant", "tomato", "1", "-n", "2", "--on", "2026-05-01"]) == 0;
    assert os.path.exists("plotkeeper.json");
    clear();
    load(garden_file());
    assert used(find_bed("bed 1")) == 2;
}

test "exit status 1 for a wrong name" {
    in_fresh_folder("main-names");
    assert status_of(["add-bed", "bed 1", "4"]) == 0;
    assert status_of(["plant", "kale", "bed 1"]) == 1;
    assert status_of(["plant", "tomato", "bed 9"]) == 1;
    assert status_of(["fits", "nowhere"]) == 1;
    assert status_of(["affected", "kale"]) == 1;
}

test "exit status 2 for a wrong command line" {
    in_fresh_folder("main-line");
    assert status_of([]) == 2;
    assert status_of(["grow"]) == 2;
    assert status_of(["plant", "tomato"]) == 2;
    assert status_of(["add-bed", "bed 1", "many"]) == 2;
    assert status_of(["--today", "someday", "water"]) == 2;
}

test "exit status 2 for a request the garden refuses" {
    in_fresh_folder("main-refused");
    status_of(["add-bed", "bed 1", "2"]);
    status_of(["plant", "potato", "bed 1"]);
    assert status_of(["plant", "tomato", "bed 1"]) == 2;
    assert status_of(["plant", "tomato", "bed 1", "--force"]) == 0;
    assert status_of(["plant", "basil", "bed 1"]) == 2;
}

test "help explains the program and each command" {
    in_fresh_folder("main-help");
    assert status_of(["--help"]) == 0;
    for command in ["beds", "plant", "water", "affected", "chat"] {
        assert status_of([command, "--help"]) == 0;
    }
    text = parser().format_help();
    assert "Exit status" in text and "plotkeeper.json" in text;
}

test "the questions run as commands" {
    in_fresh_folder("main-questions");
    status_of(["add-bed", "bed 1", "6"]);
    status_of(["plant", "basil", "bed 1", "--on", "2026-05-01"]);
    status_of(["plant", "tomato", "bed 1", "--on", "2026-05-01"]);
    for argv in [
        ["water", "--today", "2026-05-04"],
        ["harvest"],
        ["fits", "1"],
        ["affected", "basil"],
        ["pairs", "basil"],
        ["beds"],
        ["plants"],
    ] {
        assert status_of(argv) == 0, f"{argv}";
    }
    assert "1 tomato in bed 1 (helped by basil)"
        in perform("affected", parser().parse_args(["affected", "basil"]), "2026-05-04");
}
