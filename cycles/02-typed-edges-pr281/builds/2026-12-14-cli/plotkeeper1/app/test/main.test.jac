import os;

def empty_test_dir -> str {
    folder = os.environ["NEOJAC_TEST_DIR"];
    kept = os.path.join(folder, "plotkeeper.json");
    if os.path.exists(kept) {
        os.remove(kept);
    }
    return folder;
}

test "help works for the program and each command" {
    folder = empty_test_dir();
    assert run(["--help"], folder) == 0;
    assert run(["plant", "--help"], folder) == 0;
    assert run(["affected", "--help"], folder) == 0;
}

test "a wrong command line is status 2" {
    folder = empty_test_dir();
    assert run([], folder) == 2;
    assert run(["grow"], folder) == 2;
    assert run(["plant", "bed 1"], folder) == 2;
    assert run(["add-bed", "Bed 1", "many"], folder) == 2;
    assert run(["water", "--date", "yesterday"], folder) == 2;
    assert run(["relate", "basil", "loves", "tomato"], folder) == 2;
}

test "a wrong name is status 1" {
    folder = empty_test_dir();
    assert run(["add-bed", "Bed 1", "4"], folder) == 0;
    assert run(["bed", "Bed 9"], folder) == 1;
    assert run(["plant", "Bed 1", "unicorn"], folder) == 1;
    assert run(["add-bed", "bed 1", "4"], folder) == 1;
    assert run(["affected", "unicorn"], folder) == 1;
}

test "the commands change the garden and keep it in the folder" {
    folder = empty_test_dir();
    assert run(["add-bed", "Bed 2", "4"], folder) == 0;
    assert run(["plant", "2", "tomatoes", "3", "--date", "2026-06-01"], folder) == 0;
    assert run(["plant", "2", "fennel"], folder) == 3;
    assert run(["plant", "2", "fennel", "--force"], folder) == 0;
    assert run(["plant", "2", "basil"], folder) == 3;
    assert run(["watered", "2", "tomato", "--date", "2026-06-02"], folder) == 0;
    assert run(["remove", "2", "fennel"], folder) == 0;
    assert run(["add-plant", "dill", "2", "40"], folder) == 0;
    assert run(["relate", "dill", "helps", "tomato"], folder) == 0;
    g = load_garden(folder);
    t = g.bed("Bed 2").plantings();
    assert [(x.plant().name, x.count, x.watered) for x in t] == [("tomato", 3, "2026-06-02")];
    assert g.plant("tomato") in g.plant("dill").helps();
    assert run(["remove-bed", "2"], folder) == 0;
    assert load_garden(folder).beds() == [];
}

test "the questions answer with status 0" {
    folder = empty_test_dir();
    assert run(["add-bed", "Bed 1", "6"], folder) == 0;
    assert run(["plant", "1", "basil", "--date", "2026-06-01"], folder) == 0;
    assert run(["plant", "1", "tomato", "2", "--date", "2026-06-01"], folder) == 0;
    assert run(["beds"], folder) == 0;
    assert run(["plants"], folder) == 0;
    assert run(["companions", "basil"], folder) == 0;
    assert run(["water", "--date", "2026-06-05"], folder) == 0;
    assert run(["harvest", "--date", "2026-09-01"], folder) == 0;
    assert run(["fits", "1"], folder) == 0;
    assert run(["affected", "basil"], folder) == 0;
}
