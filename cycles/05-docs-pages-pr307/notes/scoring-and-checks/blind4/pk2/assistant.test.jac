def garden_for_chat -> str {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "chat.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    os.environ["PLOTKEEPER_TODAY"] = "2026-06-01";
    garden_path = path;
    seed_builtin();
    make_bed("bed 2", 6);
    return path;
}

test "a harmful planting needs the user's yes in a later turn" {
    garden_for_chat();
    turn = 1;
    assert plant_in_bed("bed 2", "tomato", 3, False).startswith("Planted 3 tomato");
    turn = 2;
    assert plant_in_bed("bed 2", "fennel", 1, True).startswith("NOT PLANTED");
    assert plant_in_bed("bed 2", "fennel", 1, True).startswith("NOT PLANTED");
    turn = 3;
    said = plant_in_bed("bed 2", "fennel", 1, True);
    assert said.startswith("Planted 1 fennel") and "fennel harms tomato" in said;
}

test "a warning is not a yes" {
    garden_for_chat();
    turn = 1;
    plant_in_bed("bed 2", "tomato", 1, False);
    assert plant_in_bed("bed 2", "fennel", 1, False).startswith("NOT PLANTED");
    turn = 2;
    assert plant_in_bed("bed 2", "fennel", 1, False).startswith("NOT PLANTED");
    assert plant_in_bed("bed 2", "potato", 1, True).startswith("NOT PLANTED");
}

test "each change the assistant makes is written to the garden file at once" {
    path = garden_for_chat();
    turn = 1;
    plant_in_bed("bed 2", "carrot", 2, False);
    record_watering("bed 2", "");
    clear_garden();
    load_garden(path);
    p = plantings_in(find_bed("bed 2"))[0];
    assert p.count == 2 and p.planted == "2026-06-01" and p.watered == "2026-06-01";
}

test "the reading tools change nothing" {
    path = garden_for_chat();
    plant_in_bed("bed 2", "basil", 1, False);
    before = os.path.getmtime(path);
    show_beds();
    show_plants();
    show_pairs("basil");
    needs_water("");
    ready_to_harvest("2026-09-01");
    what_fits_in("bed 2");
    removal_impact("basil", "");
    assert os.path.getmtime(path) == before;
    assert used(find_bed("bed 2")) == 1;
}

test "a wrong name reaches the model as a failed call" {
    garden_for_chat();
    try {
        plant_in_bed("bed 9", "tomato", 1, False);
        assert False, "planted in a bed that is not there";
    } except UnknownName {}
}

test "only the changing tools are shown as changes" {
    assert is_change("plant_in_bed") and is_change("drop_bed");
    assert not is_change("show_beds") and not is_change("removal_impact");
    assert len(TOOLS) == 14;
}
