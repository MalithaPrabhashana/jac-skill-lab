def start {
    folder = os.path.join(os.environ["NEOJAC_TEST_DIR"], "assistant");
    if not os.path.exists(folder) {
        os.makedirs(folder);
    }
    kept = os.path.join(folder, "plotkeeper.json");
    if os.path.exists(kept) {
        os.remove(kept);
    }
    open_garden(folder);
}

test "the assistant is given every read and change as a tool" {
    names = [t.name for t in TOOLS];
    for wanted in [
        "show_beds",
        "needs_water_today",
        "ready_today",
        "what_fits",
        "removal_affects",
        "new_bed",
        "plant_in_bed",
        "take_out",
        "mark_watered",
        "new_pair",
    ] {
        assert wanted in names, wanted;
    }
    for t in TOOLS {
        assert t.doc, f"{t.name} has no description";
    }
}

test "planting next to a plant it harms is refused until confirmed" {
    start();
    new_bed("bed 2", 6);
    assert plant_in_bed("bed 2", "tomatoes", 3, False).startswith("Planted 3 tomato");
    answer = plant_in_bed("bed 2", "potato", 1, False);
    assert answer.startswith("NOT PLANTED") and "tomato" in answer;
    assert "potato" not in show_beds();
    assert plant_in_bed("bed 2", "potato", 1, True).startswith("Planted 1 potato");
    assert "1 potato" in show_beds();
}

test "tools change only what they are asked to, and keep it" {
    start();
    new_bed("A", 4);
    new_bed("B", 4);
    plant_in_bed("A", "carrot", 2, False);
    before = show_beds();
    mark_watered("B", "");
    assert show_beds() == before;
    take_out("A", "carrot", 1);
    assert "1 carrot" in show_beds() and "B: 0 of 4" in show_beds();
    kept = open(os.path.join(os.environ["NEOJAC_TEST_DIR"], "assistant", "plotkeeper.json")).read();
    assert '"count": 1' in kept;
}

test "a tool given a wrong name raises, for the model to explain" {
    start();
    try {
        plant_in_bed("bed 9", "tomato", 1, False);
        assert False, "planted in a bed that is not there";
    } except UnknownName {}
    try {
        what_fits("bed 9");
        assert False, "answered for a bed that is not there";
    } except UnknownName {}
}

test "tools are called with the arguments a model sends, as JSON" {
    start();
    by_name: dict[str, ByTool] = {};
    for t in TOOLS {
        by_name[t.name] = t;
    }
    by_name["new_bed"].call({"name": "C", "room": 3});
    by_name["plant_in_bed"].call({"bed": "C", "plant": "basil", "count": 2, "confirmed": False});
    assert "2 basil" in str(by_name["show_beds"].call({}).value);
    assert "room for 1 more" in str(by_name["what_fits"].call({"bed": "C"}).value);
}
