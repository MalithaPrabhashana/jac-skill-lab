import io;

def fresh_garden -> str {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "plotkeeper.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    os.environ["PLOTKEEPER_TODAY"] = "2026-12-15";
    garden_path = path;
    for (name, every, harvest) in [
        ("tomato", 2, 75),
        ("potato", 4, 90),
        ("basil", 2, 30),
        ("carrot", 3, 70),
        ("onion", 4, 100),
        ("radish", 2, 25),
    ] {
        add_new_plant(name, every, harvest);
    }
    add_pair("onion", "helps", "carrot");
    add_pair("carrot", "helps", "tomato");
    add_pair("potato", "harms", "tomato");
    add_pair("basil", "helps", "tomato");
    return path;
}

def file_text(path: str) -> str {
    with open(path) as f {
        return f.read();
    }
}

test "the assistant is given every read and change as a tool" {
    names = [t.name for t in TOOLS];
    for wanted in [
        "list_beds",
        "what_needs_water",
        "what_is_ready",
        "what_fits",
        "removal_effects",
        "add_new_bed",
        "plant_in_bed",
        "remove_from_bed",
        "record_watering",
        "add_pair",
        "add_new_plant",
    ] {
        assert wanted in names, wanted;
    }
    assert all([t.doc != "" for t in TOOLS]);
}

test "a changing tool saves the garden; a reading one changes nothing" {
    path = fresh_garden();
    assert "Added bed 'bed 2'" in add_new_bed("bed 2", 6);
    assert os.path.exists(path);
    before = file_text(path);
    list_beds();
    what_fits("bed 2");
    what_needs_water();
    what_is_ready();
    assert file_text(path) == before;
    assert "Planted" in plant_in_bed("tomato", "2", 3, "", False);
    assert file_text(path) != before;
    assert "3 tomato" in list_beds();
}

test "a wrong name is reported to the model, not raised" {
    fresh_garden();
    add_new_bed("bed 1", 6);
    assert plant_in_bed("tomato", "bed 9", 1, "", False).startswith("ERROR (wrong name)");
    assert "bed 1" in plant_in_bed("tomato", "bed 9", 1, "", False);
    assert what_fits("nowhere").startswith("ERROR (wrong name)");
    assert remove_from_bed("kale", "bed 1", 0).startswith("ERROR (wrong name)");
}

test "a harmful neighbour needs the user's yes, in a later turn" {
    fresh_garden();
    add_new_bed("b", 10);
    plant_in_bed("potato", "b", 1, "", False);
    turn = 1;
    first = plant_in_bed("tomato", "b", 1, "", False);
    assert first.startswith("NOT PLANTED") and "potato" in first;
    same_turn = plant_in_bed("tomato", "b", 1, "", True);
    assert same_turn.startswith("NOT PLANTED");
    assert "tomato" not in list_beds();
    turn = 2;
    assert plant_in_bed("tomato", "b", 1, "", True).startswith("Planted");
    assert "1 tomato in b" in list_beds();
}

test "confirming without a warning first plants nothing harmful" {
    fresh_garden();
    add_new_bed("b", 10);
    plant_in_bed("potato", "b", 1, "", False);
    turn = 5;
    assert plant_in_bed("tomato", "b", 1, "", True).startswith("NOT PLANTED");
}

test "watering and removal record only what they are asked" {
    fresh_garden();
    add_new_bed("b", 10);
    plant_in_bed("carrot", "b", 2, "2026-12-01", False);
    plant_in_bed("basil", "b", 1, "2026-12-01", False);
    out = record_watering("b", "basil");
    assert "basil" in out and "carrot" not in out;
    assert "Removed 1 carrot" in remove_from_bed("carrot", "b", 1);
    beds_text = list_beds();
    assert "1 carrot in b, planted 2026-12-01\n" in beds_text;
    assert "basil in b, planted 2026-12-01, watered 2026-12-15" in beds_text;
}

test "the questions answer through their tools" {
    fresh_garden();
    add_new_bed("a", 20);
    plant_in_bed("onion", "a", 1, "2026-12-01", False);
    plant_in_bed("carrot", "a", 2, "2026-12-01", False);
    plant_in_bed("tomato", "a", 1, "2026-12-01", False);
    assert "affects 2 plantings" in removal_effects("onion", "");
    assert "Needs water on 2026-12-15" in what_needs_water();
    assert "Good companions:" in what_fits("a");
    assert "Nothing is ready" in what_is_ready();
}

test "chat needs the OpenAI key and says so" {
    path = fresh_garden();
    saved = os.environ.get("OPENAI_API_KEY", "");
    os.environ["OPENAI_API_KEY"] = "";
    err = io.StringIO();
    sys.stderr = err;
    status = chat(path);
    sys.stderr = sys.__stderr__;
    os.environ["OPENAI_API_KEY"] = saved;
    assert status == 1 and "OPENAI_API_KEY" in err.getvalue();
}
