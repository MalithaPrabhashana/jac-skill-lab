import os;
import tempfile;

test "the planting tool will not plant past a clash without a yes in a later message" {
    garden_path = os.path.join(
        tempfile.mkdtemp(dir=os.environ["NEOJAC_TEST_DIR"]), "plotkeeper.json"
    );
    today_text = "2026-06-01";
    load(garden_path);
    add_bed("bed 2", 8);
    turn = 1;
    assert plant_in_bed("tomatoes", "bed 2", 3, False).startswith("Planted 3 tomato in bed 2");
    turn = 2;
    said = plant_in_bed("fennel", "2", 1, False);
    assert said.startswith("NOT PLANTED") and "fennel harms tomato" in said, said;
    said = plant_in_bed("fennel", "2", 1, True);
    assert said.startswith("NOT PLANTED"), "confirmed in the same message as the warning";
    turn = 3;
    said = plant_in_bed("fennel", "bed 2", 1, True);
    assert said.startswith("Planted 1 fennel"), said;
    clear();
    load(garden_path);
    assert sorted([plant_of(p).name for p in plantings_in(find_bed("bed 2"))]) == [
        "fennel",
        "tomato",
    ];
}

test "a yes with no warning before it does not plant a clash" {
    garden_path = os.path.join(
        tempfile.mkdtemp(dir=os.environ["NEOJAC_TEST_DIR"]), "plotkeeper.json"
    );
    today_text = "2026-06-01";
    load(garden_path);
    add_bed("bed 1", 8);
    sow("tomato", "bed 1", 1, "2026-06-01");
    turn = 5;
    assert plant_in_bed("potato", "bed 1", 1, True).startswith("NOT PLANTED");
    assert len(plantings_in(find_bed("bed 1"))) == 1;
}

test "tools answer a wrong name or a refusal in words and change nothing" {
    garden_path = os.path.join(
        tempfile.mkdtemp(dir=os.environ["NEOJAC_TEST_DIR"]), "plotkeeper.json"
    );
    today_text = "2026-06-01";
    load(garden_path);
    add_bed("bed 1", 2);
    assert plant_in_bed("tomato", "bed 9", 1, False).startswith("Not done: no bed named");
    assert plant_in_bed("triffid", "bed 1", 1, False).startswith("Not done: no plant named");
    assert plant_in_bed("tomato", "bed 1", 5, False)
        == "Not done: bed 1 has room for 2 more, not 5";
    assert remove_planting("tomato", "bed 1", 0).startswith("Not done");
    assert what_fits("nowhere").startswith("Not done");
    assert len(plantings_in(find_bed("bed 1"))) == 0;
    assert not os.path.exists(garden_path);
}

test "the reading tools answer from the garden" {
    garden_path = os.path.join(
        tempfile.mkdtemp(dir=os.environ["NEOJAC_TEST_DIR"]), "plotkeeper.json"
    );
    today_text = "2026-06-04";
    load(garden_path);
    assert new_bed("bed 1", 6) == "Added bed 1, with room for 6 plants.";
    assert plant_in_bed("basil", "bed 1", 2, False).startswith("Planted");
    assert record_watering("bed 1", "") == "Recorded watering of 1 planting in bed 1 today.";
    assert "bed 1: 2/6 used (basil x2)" == list_beds();
    assert what_needs_water() == "Nothing needs water on 2026-06-04.";
    today_text = "2026-06-06";
    assert "basil x2" in what_needs_water();
    assert "helps: pepper, tomato" in plant_companions("basil");
    assert "tomato (helped by basil)" in what_fits("bed 1");
    assert new_pair("helps", "basil", "lettuce") == "Recorded: basil helps lettuce.";
    assert "basil helps lettuce" in list_pairs();
    assert remove_planting("basil", "bed 1", 0) == "Took out 2 basil from bed 1.";
    assert drop_bed("bed 1") == "Removed bed 1.";
    clear();
    load(garden_path);
    assert len(all_beds()) == 0;
    assert helps(find_plant("basil"), find_plant("lettuce"));
}
