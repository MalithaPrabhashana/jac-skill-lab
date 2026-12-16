test "the assistant's planting asks before a harmful neighbour" {
    folder = os.path.join(os.environ["NEOJAC_TEST_DIR"], "assistant-harm");
    os.makedirs(folder, exist_ok=True);
    os.chdir(folder);
    seed_builtins();
    add_new_bed("bed 1", 6);
    assert plant_in_bed("tomatoes", "1", 2, "", False).startswith("Done: Planted 2 tomato");
    answer = plant_in_bed("fennel", "bed 1", 1, "", False);
    assert answer.startswith("NOT PLANTED") and "fennel harms tomato" in answer;
    assert len(plantings_in(find_bed("bed 1"))) == 1;
    assert plant_in_bed("fennel", "bed 1", 1, "", True).startswith("Done: ");
    assert len(plantings_in(find_bed("bed 1"))) == 2;
}

test "every change the assistant makes is saved at once" {
    folder = os.path.join(os.environ["NEOJAC_TEST_DIR"], "assistant-save");
    os.makedirs(folder, exist_ok=True);
    os.chdir(folder);
    if os.path.exists(GARDEN_FILE) {
        os.remove(GARDEN_FILE);
    }
    seed_builtins();
    add_new_bed("bed 1", 6);
    assert os.path.exists(GARDEN_FILE);
    plant_in_bed("basil", "bed 1", 2, "2026-05-01", False);
    record_watering("bed 1", "basil", "2026-05-04");
    take_out("basil", "bed 1", 1);
    add_new_plant("okra", 3, 60);
    add_neighbour_pair("okra", "helps", "pepper");
    load(GARDEN_FILE);
    there = plantings_in(find_bed("bed 1"))[0];
    assert there.count == 1 and there.watered == "2026-05-04";
    assert helps(find_plant("okra"), find_plant("pepper"));
    remove_whole_bed("bed 1");
    load(GARDEN_FILE);
    assert beds() == [];
}

test "a wrong name in an action fails, so the model is told" {
    seed_builtins();
    try {
        plant_in_bed("tomato", "bed 9", 1, "", False);
        assert False, "planted in a bed that is not there";
    } except WrongName {}
}

test "the reading actions answer from the garden" {
    seed_builtins();
    add_bed("bed 1", 4);
    plant_in("tomato", "bed 1", 2, "2026-01-01", False);
    set_today("2026-01-02");
    assert "bed 1: 2 of 4 places used" in look_at_beds();
    assert "zucchini" not in look_at_plants() and "tomato" in look_at_plants();
    assert "basil helps tomato" in look_at_pairs();
    assert water_due() == "Nothing needs water on 2026-01-02.";
    set_today("2026-03-20");
    assert "bed 1: 2 tomato" in water_due() and "bed 1: 2 tomato" in harvest_due();
    assert "basil (helps tomato)" in what_can_go_in("1");
    assert affected_by_removing("tomato", "") == "Removing tomato affects no other planting.";
}

test "chat without a key says so and changes nothing" {
    os.environ.pop("OPENAI_API_KEY", None);
    os.environ.pop("JAC_LLM_KEY", None);
    assert not has_key();
    assert chat() == 3;
}
