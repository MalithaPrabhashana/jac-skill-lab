def in_test_folder {
    os.chdir(os.environ["NEOJAC_TEST_DIR"]);
    for name in os.listdir(".") {
        if name.startswith(GARDEN_FILE) {
            os.remove(name);
        }
    }
    os.environ["PLOTKEEPER_TODAY"] = "2026-06-01";
}

test "help explains the program and each command, with status 0" {
    in_test_folder();
    assert run(["--help"]) == 0;
    for command in ["beds", "plant", "water", "harvest", "fits", "affected", "chat", "watered"] {
        assert run([command, "--help"]) == 0, command;
    }
    assert not os.path.exists(GARDEN_FILE);
}

test "a wrong command line is status 2" {
    in_test_folder();
    assert run([]) == 2;
    assert run(["dig"]) == 2;
    assert run(["plant"]) == 2;
    assert run(["add-bed", "bed 1", "lots"]) == 2;
    assert run(["add-pair", "basil", "dill", "loves"]) == 2;
    assert run(["beds", "--colour"]) == 2;
}

test "a wrong name is status 1" {
    in_test_folder();
    assert run(["add-bed", "bed 1", "4"]) == 0;
    assert run(["plant", "tomato", "bed 9"]) == 1;
    assert run(["plant", "kale", "bed 1"]) == 1;
    assert run(["remove", "42"]) == 1;
    assert run(["fits", "bed 7"]) == 1;
    assert run(["affected", "kale"]) == 1;
}

test "a refusal is status 3 and changes nothing" {
    in_test_folder();
    assert run(["add-bed", "bed 1", "4"]) == 0;
    assert run(["add-bed", "Bed 1", "4"]) == 3;
    assert run(["plant", "tomato", "bed 1", "-n", "2"]) == 0;
    assert run(["plant", "potato", "bed 1"]) == 3;
    assert run(["plant", "basil", "bed 1", "-n", "3"]) == 3;
    assert len(open_keeper(GARDEN_FILE, today_from_env()).garden.plantings()) == 1;
    assert run(["plant", "potato", "bed 1", "--force"]) == 0;
    assert len(open_keeper(GARDEN_FILE, today_from_env()).garden.plantings()) == 2;
}

test "the garden is kept between runs in the current folder" {
    in_test_folder();
    assert run(["add-bed", "bed 1", "6"]) == 0;
    assert run(["add-plant", "kale", "--water-every", "3", "--harvest-after", "55"]) == 0;
    assert run(["add-pair", "kale", "dill", "helps"]) == 0;
    assert run(["plant", "kale", "1", "-n", "2", "--date", "2026-05-01"]) == 0;
    assert run(["watered", "1"]) == 0;
    g = open_keeper(GARDEN_FILE, today_from_env()).garden;
    p = g.find_planting(1);
    assert p.kind().name == "kale" and p.count == 2;
    assert p.watered == parse_day("2026-06-01");
    assert run(["remove", "1"]) == 0;
    assert run(["remove-bed", "bed 1"]) == 0;
    assert open_keeper(GARDEN_FILE, today_from_env()).garden.beds() == [];
    assert "kale" in [x.name for x in open_keeper(GARDEN_FILE, today_from_env()).garden.plants()];
}

test "the questions run as commands" {
    in_test_folder();
    assert run(["add-bed", "bed 1", "6"]) == 0;
    assert run(["plant", "basil", "bed 1", "--date", "2026-04-01"]) == 0;
    for command in [
        ["water"],
        ["harvest"],
        ["fits", "bed 1"],
        ["affected", "basil"],
        ["affected", "#1"],
        ["pairs", "basil"],
        ["plantings"],
    ] {
        assert run(command) == 0, " ".join(command);
    }
    assert run(["watered", "--all-due"]) == 0;
}
