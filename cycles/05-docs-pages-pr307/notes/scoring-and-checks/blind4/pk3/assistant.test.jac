test "the assistant is given every read and change as a tool" {
    names = [t.name for t in TOOLS];
    for wanted in [
        "garden_overview",
        "needs_water_today",
        "ready_today",
        "what_fits",
        "affected_if_removed",
        "plant_in_bed",
        "record_watering",
        "remove_planting",
    ] {
        assert wanted in names, wanted;
    }
    assert all([t.doc for t in TOOLS]);
}

test "plant_in_bed does not plant beside a harmful plant until confirmed" {
    folder = os.path.join(os.environ["NEOJAC_TEST_DIR"], "assistant-plant");
    os.makedirs(folder, exist_ok=True);
    os.chdir(folder);
    seed();
    add_bed("bed 2", 6);
    assert plant_in_bed("2", "tomatoes", 3, False).startswith("Planted #1: 3 tomato in bed 2");
    said = plant_in_bed("bed 2", "fennel", 1, False);
    assert said.startswith("NOT PLANTED") and "tomato" in said;
    assert len(plantings_in(find_bed("bed 2"))) == 1;
    assert plant_in_bed("bed 2", "fennel", 1, True).startswith("Planted #2");
    assert len(plantings_in(find_bed("bed 2"))) == 2;
    assert os.path.exists("plotkeeper.json");
}

test "the tools raise on a wrong name, which the model is told" {
    seed();
    for attempt in [1, 2, 3] {
        try {
            if attempt == 1 {
                plant_in_bed("nowhere", "tomato", 1, False);
            } elif attempt == 2 {
                what_fits("nowhere");
            } else {
                remove_planting(5);
            }
            assert False, f"attempt {attempt} raised nothing";
        } except UnknownName {}
    }
}

test "record_watering waters by number or by bed, and nothing when given neither" {
    folder = os.path.join(os.environ["NEOJAC_TEST_DIR"], "assistant-water");
    os.makedirs(folder, exist_ok=True);
    os.chdir(folder);
    seed();
    set_today("2026-05-01");
    add_bed("north", 6);
    add_bed("south", 6);
    put_in("north", "tomato", 1, "2026-04-01");
    put_in("south", "carrot", 1, "2026-04-01");
    put_in("south", "onion", 1, "2026-04-01");
    assert record_watering([], "").startswith("Nothing recorded");
    record_watering([1], "");
    assert find_planting(1).watered == "2026-05-01" and find_planting(2).watered == "2026-04-01";
    record_watering([], "south");
    assert find_planting(2).watered == "2026-05-01" and find_planting(3).watered == "2026-05-01";
    assert needs_water_today().startswith("Nothing needs water");
}
