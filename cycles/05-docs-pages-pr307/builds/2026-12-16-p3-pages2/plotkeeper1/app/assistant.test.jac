import json;

def fresh(name: str) -> str {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], name);
    if os.path.exists(path) {
        os.remove(path);
    }
    open_garden(path);
    chat_today = date(2026, 6, 10);
    return path;
}

def kept_beds(path: str) -> dict[str, list[str]] {
    with open(path) as f {
        kept: any = json.load(f);
    }
    return {str(b["name"]): [str(p["plant"]) for p in b["plantings"]] for b in kept["beds"]};
}

test "every action is a tool, and only the reading ones may run together" {
    names = [t.name for t in TOOLS];
    for wanted in [
        "list_beds",
        "plant_in_bed",
        "needs_water_today",
        "harvest_ready",
        "what_can_go_in",
        "affected_if_removed",
        "record_watering",
    ] {
        assert wanted in names, wanted;
    }
    together = sorted([t.name for t in TOOLS if not t.alone]);
    assert together == ["list_beds", "list_pairs", "list_plants"];
    for t in TOOLS {
        assert t.doc, f"{t.name} has no sem";
    }
}

test "a change made by a tool is saved at once" {
    path = fresh("saved.json");
    assert create_bed("bed 2", 8).startswith("Added bed 2");
    assert plant_in_bed("bed 2", "tomatoes", 3, "", False).startswith("Planted 3 tomato in bed 2");
    assert kept_beds(path) == {"bed 2": ["tomato"]};
    assert take_out("bed 2", "tomato").startswith("Took 3 tomato");
    assert kept_beds(path) == {"bed 2": []};
}

test "a question changes nothing" {
    path = fresh("questions.json");
    create_bed("bed 2", 8);
    plant_in_bed("bed 2", "basil", 2, "2026-06-01", False);
    with open(path) as f {
        before = f.read();
    }
    for said in [
        list_beds(),
        list_plants(),
        list_pairs("basil"),
        needs_water_today(),
        harvest_ready(),
        affected_if_removed("basil", ""),
    ] {
        assert said;
    }
    with open(path) as f {
        assert f.read() == before;
    }
    assert "2 basil in bed 2" in needs_water_today();
}

test "a clash is planted only after the user was told of it" {
    path = fresh("clash.json");
    create_bed("bed 2", 8);
    plant_in_bed("bed 2", "tomato", 3, "", False);
    first = plant_in_bed("bed 2", "fennel", 1, "", True);
    assert first.startswith("NOT PLANTED"), first;
    assert "ask the user first" in first;
    assert kept_beds(path) == {"bed 2": ["tomato"]};
    second = plant_in_bed("bed 2", "fennel", 1, "", True);
    assert second.startswith("Planted 1 fennel"), second;
    assert kept_beds(path) == {"bed 2": ["tomato", "fennel"]};
}

test "a refused planting asks, and is not planted without confirming" {
    fresh("ask.json");
    create_bed("bed 2", 8);
    plant_in_bed("bed 2", "tomato", 3, "", False);
    said = plant_in_bed("bed 2", "potatoes", 1, "", False);
    assert said.startswith("NOT PLANTED") and "potato harms tomato" in said and "ask" in said;
    assert plant_in_bed("bed 2", "potato", 1, "", False).startswith("NOT PLANTED");
    assert plant_in_bed("bed 2", "potato", 1, "", True).startswith("Planted");
}

test "what can go in a bed counts as telling the user of its clashes" {
    fresh("fits.json");
    create_bed("bed 2", 8);
    plant_in_bed("bed 2", "tomato", 3, "", False);
    assert "Keep out: fennel" in what_can_go_in("bed 2");
    assert plant_in_bed("bed 2", "fennel", 1, "", True).startswith("Planted");
    assert plant_in_bed("bed 2", "dill", 1, "", True).startswith("Planted");
}

test "a wrong name or a bad value is reported, not raised" {
    fresh("wrong.json");
    create_bed("bed 1", 2);
    assert plant_in_bed("bed 9", "tomato", 1, "", False).startswith(
        "NOT DONE: there is no bed called 'bed 9'"
    );
    assert plant_in_bed("bed 1", "triffid", 1, "", False).startswith("NOT DONE");
    assert plant_in_bed("bed 1", "tomato", 1, "June", False).startswith("NOT DONE");
    assert plant_in_bed("bed 1", "tomato", 5, "", False).startswith(
        "NOT DONE: bed 1 has room for 2 more"
    );
    assert record_pair("basil", "loves", "tomato").startswith("NOT DONE");
    assert what_can_go_in("bed 9").startswith("NOT FOUND");
    assert affected_if_removed("triffid", "").startswith("NOT FOUND");
    assert create_bed("bed 1", 3).startswith("NOT DONE");
}

test "watering is recorded on the chat's day" {
    fresh("watering.json");
    create_bed("bed 1", 5);
    plant_in_bed("bed 1", "lettuce", 2, "2026-06-01", False);
    assert record_watering("bed 1", "").startswith("Watered 1 planting");
    assert plantings_in(find_bed("bed 1"))[0].watered == date(2026, 6, 10);
}
