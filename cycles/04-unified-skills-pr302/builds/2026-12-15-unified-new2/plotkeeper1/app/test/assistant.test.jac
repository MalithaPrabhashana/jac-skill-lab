import os;
import from datetime { date }
import from stdjac { ByEvent, ByEventKind }

test "plant_bed refuses next to a harmful plant until the user confirms" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "confirm.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    load_garden(path);
    assert create_bed("bed 2", 6).startswith("Added bed 2");
    assert plant_bed("bed 2", "tomatoes", 3).startswith("Planted 3 tomato in bed 2");
    answer = plant_bed("bed 2", "fennel", 1);
    assert answer.startswith("NOT PLANTED"), answer;
    assert "fennel harms tomato" in answer;
    load_garden(path);
    assert used(find_bed("bed 2")) == 3;
    assert plant_bed("bed 2", "fennel", 1, True).startswith("Planted 1 fennel");
    load_garden(path);
    assert used(find_bed("bed 2")) == 4;
    assert plantings_in(find_bed("bed 2"))[0].planted == date.today().isoformat();
}

test "the tools that change the garden save it" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "tools.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    load_garden(path);
    create_bed("bed 1", 4);
    create_plant("kale", 3, 55);
    record_pair("kale", "Helps", "onion");
    plant_bed("bed 1", "kale", 2);
    remove_plants("bed 1", "kale", 1);
    mark_watered("bed 1");
    load_garden(path);
    assert used(find_bed("bed 1")) == 1;
    assert "kale helps onion" in list_pairs("kale");
    assert "kale: water every 3 day(s)" in list_plants();
    assert delete_bed("bed 1", True).startswith("Removed bed 1");
    load_garden(path);
    assert list_beds() == "There are no beds yet.";
}

test "the reading tools answer the questions" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "reads.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    load_garden(path);
    create_bed("bed 1", 10);
    plant_bed("bed 1", "basil", 1);
    plant_bed("bed 1", "tomato", 2);
    plant_bed("bed 1", "carrot", 2);
    assert "bed 1: 5 of 10 places used" in show_bed("1");
    assert water_today().startswith("Nothing needs water");
    assert harvest_today().startswith("Nothing is ready");
    fit = fits_bed("bed 1");
    assert "room for 5 more" in fit;
    assert "fennel" not in fit and "dill" not in fit;
    hit = affected_by_removing("basil");
    assert "bed 1: 2 tomato (helped by basil)" in hit;
    assert "bed 1: 2 carrot (helped by tomato)" in hit;
    assert today_is() == date.today().isoformat();
}

test "a tool given a wrong name raises, for the model to be told" {
    load_garden(os.path.join(os.environ["NEOJAC_TEST_DIR"], "absent.json"));
    try {
        plant_bed("bed 9", "tomato", 1);
        assert False, "planted in a bed that is not there";
    } except WrongName {}
}

test "the answer is printed and returned as it streams in" {
    events = [
        ByEvent(kind=ByEventKind.TOOL_CALL, tool="list_beds"),
        ByEvent(kind=ByEventKind.TEXT, text="Bed 2 "),
        ByEvent(kind=ByEventKind.TEXT, text="has room."),
        ByEvent(kind=ByEventKind.DONE, text="Bed 2 has room."),
    ];
    assert show_events(iter(events)) == "Bed 2 has room.";
}

test "the key is looked for in the environment" {
    os.environ.pop("JAC_LLM_KEY", None);
    os.environ["OPENAI_API_KEY"] = "";
    assert not has_key();
    os.environ["OPENAI_API_KEY"] = "sk-test";
    assert has_key();
}
