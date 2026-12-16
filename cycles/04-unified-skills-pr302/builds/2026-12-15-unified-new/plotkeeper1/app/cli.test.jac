import os;

def in_test_dir(name: str) {
    folder = os.path.join(os.environ["NEOJAC_TEST_DIR"], name);
    os.makedirs(folder, exist_ok=True);
    os.chdir(folder);
    if os.path.exists("plotkeeper.json") {
        os.remove("plotkeeper.json");
    }
}

test "help works for the program and each command" {
    in_test_dir("t1");
    assert run_cli(["--help"]) == 0;
    assert run_cli(["help"]) == 0;
    for c in commands() {
        assert run_cli([c.name, "--help"]) == 0, c.name;
        assert c.name in command_help(c);
    }
    assert run_cli(["help", "plant"]) == 0;
}

test "a wrong command line is status 2" {
    in_test_dir("t2");
    assert run_cli([]) == 2;
    assert run_cli(["grow"]) == 2;
    assert run_cli(["beds", "--loud"]) == 2;
    assert run_cli(["add-bed", "A"]) == 2;
    assert run_cli(["add-bed", "A", "lots"]) == 2;
    assert run_cli(["plant", "a", "b", "c", "d"]) == 2;
    assert run_cli(["water", "--today"]) == 2;
    assert run_cli(["water", "--today", "soon"]) == 2;
}

test "a wrong name is status 1" {
    in_test_dir("t3");
    assert run_cli(["add-bed", "A", "3"]) == 0;
    assert run_cli(["plant", "triffid", "A"]) == 1;
    assert run_cli(["plant", "tomato", "Z"]) == 1;
    assert run_cli(["fits", "Z"]) == 1;
    assert run_cli(["affected", "triffid"]) == 1;
    assert run_cli(["unplant", "tomato", "A"]) == 1;
    assert run_cli(["remove-bed", "Z"]) == 1;
}

test "commands change the garden in the current folder" {
    in_test_dir("t4");
    assert run_cli(["add-bed", "Bed 2", "5"]) == 0;
    assert run_cli(["plant", "tomatoes", "bed 2", "3", "--date", "2026-12-01"]) == 0;
    assert os.path.exists("plotkeeper.json");
    assert run_cli(["plant", "potato", "bed 2"]) == 2;
    assert run_cli(["plant", "potato", "bed 2", "--force"]) == 0;
    assert run_cli(["plant", "basil", "bed 2", "9"]) == 2;
    assert run_cli(["watered", "bed 2", "--date=2026-12-02"]) == 0;
    for name in ["beds", "plants", "pairs", "plantings", "water", "harvest"] {
        assert run_cli([name]) == 0, name;
    }
    assert run_cli(["fits", "bed 2"]) == 0;
    assert run_cli(["affected", "tomato"]) == 0;
    assert run_cli(["add-plant", "kale", "3", "55"]) == 0;
    assert run_cli(["add-pair", "kale", "helps", "tomato"]) == 0;
    load_garden("plotkeeper.json");
    assert len(plantings()) == 2;
    assert [p.watered for p in plantings()] == ["2026-12-02", "2026-12-02"];
    assert helps(find_plant("kale"), find_plant("tomato"));
    assert run_cli(["unplant", "potato", "bed 2"]) == 0;
    assert run_cli(["remove-bed", "bed 2"]) == 0;
    load_garden("plotkeeper.json");
    assert len(beds()) == 0;
}
