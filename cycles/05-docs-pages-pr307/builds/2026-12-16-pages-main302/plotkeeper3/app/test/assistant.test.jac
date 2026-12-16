test "a harmful planting waits for the user's yes in a later message" {
    seed();
    add_bed("bed 2", 6);
    put("potato", "bed 2", 1, "2026-05-01", False);
    on_day = "2026-05-02";
    turn = 1;
    said = plant_in_bed("tomato", "bed 2", 3, False);
    assert said.startswith("Not planted yet") and "potato" in said;
    said = plant_in_bed("tomato", "bed 2", 3, True);
    assert said.startswith("Not planted yet"), "confirmed in the same message as the warning";
    assert used(find_bed("bed 2")) == 1;
    turn = 2;
    said = plant_in_bed("tomato", "bed 2", 3, True);
    assert said.startswith("Planted 3 tomato"), said;
    assert used(find_bed("bed 2")) == 4;
}

test "confirming with no warning given first plants nothing" {
    seed();
    add_bed("bed 2", 6);
    put("potato", "bed 2", 1, "2026-05-01", False);
    on_day = "2026-05-02";
    turn = 5;
    assert plant_in_bed("tomato", "2", 1, True).startswith("Not planted yet");
    assert used(find_bed("bed 2")) == 1;
}

test "a planting with no harm goes ahead at once" {
    seed();
    add_bed("bed 1", 6);
    on_day = "2026-05-02";
    turn = 1;
    said = plant_in_bed("tomatoes", "1", 3, False);
    assert said.startswith("Planted 3 tomato in bed 1 on 2026-05-02"), said;
}

test "tools answer a wrong name or a full bed in words, changing nothing" {
    seed();
    add_bed("bed 1", 2);
    on_day = "2026-05-02";
    turn = 1;
    assert plant_in_bed("kale", "bed 1", 1, False).startswith("Not done: no plant called 'kale'");
    assert plant_in_bed("tomato", "bed 7", 1, False).startswith("Not done: no bed called 'bed 7'");
    assert plant_in_bed("tomato", "bed 1", 5, False).startswith("Not done: bed 1 has room for 2");
    assert remove_plants("tomato", "bed 1", 0).startswith("Not done");
    assert what_fits("bed 9").startswith("Not done");
    assert used(find_bed("bed 1")) == 0;
}

test "the reading tools describe the garden" {
    seed();
    add_bed("bed 1", 6);
    put("basil", "bed 1", 1, "2026-05-01", False);
    put("tomato", "bed 1", 1, "2026-05-01", False);
    on_day = "2026-05-04";
    assert "1 basil" in list_beds();
    assert "basil helps: tomato" in plant_pairs("basil");
    assert "bed 1: 1 basil" in needs_water_today();
    assert "Nothing is ready" in ready_today();
    assert "potato (harms or is harmed by tomato)" in what_fits("bed 1");
    assert "1 tomato in bed 1 (helped by basil)" in removing_affects("basil", "");
}

test "the changing tools change only what they are asked" {
    seed();
    on_day = "2026-05-02";
    assert new_bed("bed 3", 4) == "Added bed 3, with room for 4.";
    assert new_plant("kale", 3, 55).startswith("Added kale");
    assert new_pair("kale", "helps", "onion") == "Noted: kale helps onion.";
    plant_in_bed("kale", "bed 3", 2, False);
    assert record_watered("bed 3", "kale").startswith("Recorded that 1 planting(s)");
    assert remove_plants("kale", "bed 3", 1) == "Took 1 kale out of bed 3.";
    assert used(find_bed("bed 3")) == 1;
    assert drop_bed("bed 3") == "Removed bed 3 and everything in it.";
    assert beds() == [];
}
