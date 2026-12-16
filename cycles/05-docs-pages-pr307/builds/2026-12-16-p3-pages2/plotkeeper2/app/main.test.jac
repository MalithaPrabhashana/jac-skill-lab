import os;

test "the commands change the garden and keep it in the folder" {
    folder = os.path.join(os.environ["NEOJAC_TEST_DIR"], "main-keep");
    os.makedirs(folder, exist_ok=True);
    os.chdir(folder);
    if os.path.exists("plotkeeper.json") {
        os.remove("plotkeeper.json");
    }
    assert run(["add-bed", "bed 2", "6"]) == OK;
    assert os.path.exists("plotkeeper.json");
    assert run(["plant", "tomatoes", "2", "-n", "3", "--date", "2026-03-01"]) == OK;
    assert run(["add-plant", "okra", "--water", "3", "--harvest", "60"]) == OK;
    assert run(["add-pair", "okra", "helps", "tomato"]) == OK;
    assert run(["watered", "bed 2", "--date", "2026-03-02"]) == OK;
    assert run(["remove", "tomato", "bed 2", "-n", "1"]) == OK;
    for command in [
        ["beds"],
        ["plants"],
        ["pairs"],
        ["water"],
        ["harvest"],
        ["fits", "2"],
        ["affected", "okra"],
    ] {
        assert run(command) == OK, f"{command} failed";
    }
    load(GARDEN_FILE);
    there = plantings_in(find_bed("bed 2"))[0];
    assert there.count == 2 and there.watered == "2026-03-02";
    assert helps(find_plant("okra"), find_plant("tomato"));
}

test "a wrong name exits 1" {
    folder = os.path.join(os.environ["NEOJAC_TEST_DIR"], "main-name");
    os.makedirs(folder, exist_ok=True);
    os.chdir(folder);
    if os.path.exists("plotkeeper.json") {
        os.remove("plotkeeper.json");
    }
    assert run(["add-bed", "bed 1", "4"]) == OK;
    assert run(["plant", "triffid", "bed 1"]) == BAD_NAME;
    assert run(["plant", "tomato", "bed 7"]) == BAD_NAME;
    assert run(["add-bed", "bed 1", "4"]) == BAD_NAME;
    assert run(["fits", "nowhere"]) == BAD_NAME;
    assert run(["affected", "triffid"]) == BAD_NAME;
    assert run(["remove-bed", "bed 9"]) == BAD_NAME;
}

test "a wrong command line exits 2" {
    folder = os.path.join(os.environ["NEOJAC_TEST_DIR"], "main-line");
    os.makedirs(folder, exist_ok=True);
    os.chdir(folder);
    for argv in [
        [],
        ["frob"],
        ["add-bed", "bed 1"],
        ["add-bed", "bed 1", "many"],
        ["plant", "tomato", "1", "-n", "x"],
        ["--today", "soon", "water"],
    ] {
        try {
            run(argv);
            assert False, f"{argv} was accepted";
        } except SystemExit as e {
            assert e.code == BAD_LINE, f"{argv} exited {e.code}";
        }
    }
    assert run(["plant", "tomato", "1", "--date", "2026-02-30"]) == BAD_LINE;
}

test "help explains itself and exits 0" {
    for argv in [["--help"], ["plant", "--help"], ["affected", "-h"], ["chat", "--help"]] {
        try {
            run(argv);
            assert False, f"{argv} did not exit";
        } except SystemExit as e {
            assert e.code == OK or e.code is None, f"{argv} exited {e.code}";
        }
    }
    assert "exit status" in make_parser().format_help();
}

test "a refused change exits 3 and changes nothing" {
    folder = os.path.join(os.environ["NEOJAC_TEST_DIR"], "main-refused");
    os.makedirs(folder, exist_ok=True);
    os.chdir(folder);
    if os.path.exists("plotkeeper.json") {
        os.remove("plotkeeper.json");
    }
    assert run(["add-bed", "bed 1", "3"]) == OK;
    assert run(["plant", "tomato", "bed 1", "-n", "2"]) == OK;
    assert run(["plant", "fennel", "bed 1"]) == NOT_DONE;
    assert run(["plant", "basil", "bed 1", "-n", "2"]) == NOT_DONE;
    load(GARDEN_FILE);
    assert used(find_bed("bed 1")) == 2;
    assert run(["plant", "fennel", "bed 1", "--force"]) == OK;
}
