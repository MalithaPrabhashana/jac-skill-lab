import os;

def fresh_folder(name: str) -> str {
    folder = os.path.join(os.environ["NEOJAC_TEST_DIR"], name);
    os.makedirs(folder, exist_ok=True);
    kept = os.path.join(folder, "plotkeeper.json");
    if os.path.exists(kept) {
        os.remove(kept);
    }
    os.chdir(folder);
    return folder;
}

test "help explains the program and each command, with status 0" {
    assert run(["--help"]) == 0;
    for command in ["beds", "plant", "water", "harvest", "fits", "affected", "chat"] {
        assert run([command, "--help"]) == 0, command;
    }
}

test "a wrong command line is status 2" {
    fresh_folder("cli-usage");
    assert run([]) == 2;
    assert run(["frobnicate"]) == 2;
    assert run(["plant", "tomato"]) == 2;
    assert run(["add-bed", "north", "lots"]) == 2;
    assert run(["water", "--date", "soon"]) == 2;
    assert run(["add-pair", "basil", "likes", "tomato"]) == 2;
    assert not os.path.exists("plotkeeper.json");
}

test "a wrong name is status 1, and changes nothing" {
    fresh_folder("cli-names");
    assert run(["add-bed", "north", "4"]) == 0;
    assert run(["bed", "south"]) == 1;
    assert run(["plant", "triffid", "north"]) == 1;
    assert run(["plant", "tomato", "south"]) == 1;
    assert run(["pairs", "triffid"]) == 1;
    assert run(["affected", "tomato"]) == 1;
    open_garden();
    assert plantings() == [];
}

test "the garden is kept in the current folder between runs" {
    folder = fresh_folder("cli-kept");
    assert run(["add-bed", "Bed 2", "6"]) == 0;
    assert os.path.exists(os.path.join(folder, "plotkeeper.json"));
    assert run(["plant", "tomatoes", "bed 2", "-n", "3", "--date", "2026-05-01"]) == 0;
    assert run(["plant", "basil", "bed 2"]) == 0;
    open_garden();
    there = sorted([(plant_of(p).name, p.count) for p in plantings_in(find_bed("bed 2"))]);
    assert there == [("basil", 1), ("tomato", 3)];
}

test "a harmful neighbour is refused unless --anyway" {
    fresh_folder("cli-anyway");
    run(["add-bed", "north", "6"]);
    assert run(["plant", "tomato", "north"]) == 0;
    assert run(["plant", "potato", "north"]) == 1;
    open_garden();
    assert len(plantings()) == 1;
    assert run(["plant", "potato", "north", "--anyway"]) == 0;
    open_garden();
    assert len(plantings()) == 2;
}

test "every plain command runs" {
    fresh_folder("cli-all");
    steps = [
        ["add-bed", "north", "10"],
        ["beds"],
        ["bed", "north"],
        ["plants"],
        ["add-plant", "kale", "3", "55"],
        ["add-pair", "kale", "helps", "bean"],
        ["pairs", "kale"],
        ["plant", "basil", "north", "--date", "2026-05-01"],
        ["plant", "tomato", "north", "-n", "2", "--date", "2026-05-01"],
        ["water", "--date", "2026-05-04"],
        ["watered", "north", "--plant", "basil", "--date", "2026-05-04"],
        ["harvest", "--date", "2026-07-20"],
        ["fits", "north"],
        ["affected", "basil", "--bed", "north"],
        ["unplant", "tomato", "north", "-n", "1"],
        ["remove-bed", "north"],
    ];
    for argv in steps {
        assert run(argv) == 0, " ".join(argv);
    }
    open_garden();
    assert beds() == [];
    assert find_plant("kale").days_to_harvest == 55;
}

test "chat without a key says so instead of calling a model" {
    fresh_folder("cli-chat");
    os.environ.pop("OPENAI_API_KEY", None);
    os.environ.pop("JAC_LLM_KEY", None);
    assert run(["chat"]) == 1;
}
