import os;
import from garden { plantings_in }

def fresh_folder {
    os.chdir(os.environ["NEOJAC_TEST_DIR"]);
    for name in ["plotkeeper.json", "plotkeeper.json.tmp"] {
        if os.path.exists(name) {
            os.remove(name);
        }
    }
    load_garden();
}

test "the planting tool asks before planting next to a plant it harms" {
    fresh_folder();
    assert create_bed("bed 1", 5) == "Added bed 1, with room for 5.";
    assert plant_in_bed("tomato", "1", 2, "", False).startswith("Planted 2 x tomato in bed 1");
    said = plant_in_bed("fennel", "bed 1", 1, "", False);
    assert said.startswith("NOT PLANTED: fennel and tomato harm each other in bed 1");
    load_garden();
    assert [plant_of(p).name for p in plantings_in(find_bed("1"))] == ["tomato"];
    assert plant_in_bed("fennel", "bed 1", 1, "", True).startswith("Planted 1 x fennel");
    load_garden();
    assert len(plantings_in(find_bed("1"))) == 2;
}

test "every change a tool makes is kept in the folder's garden" {
    fresh_folder();
    create_bed("herbs", 4);
    learn_plant("chive", 2, 60);
    record_pair("chive", True, "carrot", False);
    plant_in_bed("chives", "herbs", 2, "2026-05-01", False);
    mark_watered("herbs", "", "2026-05-03");
    load_garden();
    p = plantings_in(find_bed("herbs"))[0];
    assert plant_of(p).name == "chive" and p.watered == date(2026, 5, 3);
    assert "chive helps carrot" in list_pairs("chive");
    assert take_out("chive", "herbs", 0) == "Took 2 x chive out of herbs.";
    assert change_bed_room("herbs", 6) == "herbs now has room for 6.";
    assert delete_bed("herbs") == "Removed herbs and its 0 planting(s).";
    load_garden();
    assert "No beds yet" in list_beds();
}

test "the reading tools answer the questions" {
    fresh_folder();
    create_bed("1", 6);
    plant_in_bed("basil", "1", 1, "2026-01-01", False);
    plant_in_bed("tomato", "1", 2, "2026-01-01", False);
    assert "1: 2 x tomato" in water_due("2026-01-02");
    assert "tomato" in harvest_ready("2026-06-01");
    assert "Keep out:\n  fennel: harms tomato" in bed_options("1");
    assert "1 planting(s)" in removal_effects("basil", "");
    assert "tomato" in list_plants();
}

test "a tool given a wrong name fails with a reason the model can pass on" {
    fresh_folder();
    try {
        plant_in_bed("tomato", "bed 9", 1, "", False);
        assert False, "planted in a bed that is not there";
    } except GardenError as e {
        assert "no bed called 'bed 9'" in str(e);
    }
    try {
        water_due("next week");
        assert False, "took a date that is no date";
    } except GardenError {}
}

test "chat without a key says so and exits 1 without asking the model" {
    fresh_folder();
    os.environ["OPENAI_API_KEY"] = "";
    assert chat_loop() == 1;
}
