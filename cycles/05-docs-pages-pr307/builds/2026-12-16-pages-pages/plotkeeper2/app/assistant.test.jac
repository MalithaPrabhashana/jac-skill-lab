def fresh_garden(name: str) {
    folder = os.path.join(os.environ["NEOJAC_TEST_DIR"], name);
    os.makedirs(folder, exist_ok=True);
    kept = os.path.join(folder, "plotkeeper.json");
    if os.path.exists(kept) {
        os.remove(kept);
    }
    open_garden(kept);
}

test "the assistant is given every action, and the reading ones are marked as reads" {
    names = [t.name for t in TOOLS];
    for wanted in [
        "list_beds",
        "needing_water",
        "ready_now",
        "fits_in_bed",
        "affected_if_removed",
        "put_plant",
        "take_out",
        "mark_watered",
        "create_bed",
    ] {
        assert wanted in names, wanted;
    }
    alone = {t.name: t.alone for t in TOOLS};
    assert not alone["list_beds"];
    assert alone["put_plant"] and alone["create_bed"];
    assert all([t.doc != "" for t in TOOLS]);
}

test "planting beside a harmful neighbour waits for the user's yes" {
    fresh_garden("tool-confirm");
    assert "Added bed" in create_bed("bed 1", 6);
    assert "Planted 1 tomato" in put_plant("tomato", "bed 1", 1, "", False);
    said = put_plant("potato", "bed 1", 2, "", False);
    assert said.startswith("NOT PLANTED") and "potato harms tomato" in said;
    assert "potato" not in list_beds();
    said = put_plant("potato", "bed 1", 2, "", True);
    assert said.startswith("Planted 2 potatoes");
    assert "2 potatoes" in list_beds();
}

test "the actions change the garden and keep it" {
    fresh_garden("tool-actions");
    create_bed("north", 8);
    put_plant("basil", "north", 1, "2026-05-01", False);
    put_plant("tomatoes", "north", 3, "2026-05-01", False);
    assert "1 basil" in look_at_bed("north");
    assert "basil" in needing_water();
    assert "Recorded watering for 1 planting" in mark_watered("north", "basil", "");
    assert "3 tomatoes" in affected_if_removed("basil", "north");
    assert "Took 1 tomato" in take_out("tomato", "north", 1);
    assert "kale" in new_plant("kale", 3, 55);
    assert new_pair("kale", "helps", "tomato") == "kale helps tomato";
    assert "kale" in fits_in_bed("north");
    clear();
    open_garden(garden_path);
    assert "2 tomatoes" in list_beds();
    assert "kale" in companions_of("tomato");
    assert "Removed bed 'north'" in delete_bed("north");
}

test "an action on a wrong name fails, so the model is told why" {
    fresh_garden("tool-names");
    try {
        put_plant("tomato", "bed 9", 1, "", False);
        assert False, "planted in a bed that is not there";
    } except NotFound as e {
        assert "bed 9" in str(e);
    }
}
