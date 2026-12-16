def start(name: str) {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], name);
    if os.path.exists(path) {
        os.remove(path);
    }
    load(path);
    garden_path = path;
}

def kept -> str {
    with open(garden_path) as f {
        return f.read();
    }
}

test "every action the assistant has is a tool with a description" {
    assert len(TOOLS) == 14;
    for name in CHANGES {
        assert name in [t.name for t in TOOLS], name;
    }
}

test "the changing actions change the garden and keep it" {
    start("actions.json");
    assert add_bed_to_garden("2", 6) == "added bed 2 with room for 6";
    assert plant_in_bed("tomatoes", "bed 2", 3, "2026-05-01", False).startswith(
        "planted 3 tomato in bed 2"
    );
    assert '"plant": "tomato"' in kept();
    assert record_watering("2", "", "2026-05-03").startswith("recorded watering of 1");
    assert '"watered": "2026-05-03"' in kept();
    assert add_plant_kind("pepper", 2, 70).startswith("added pepper");
    assert add_pair("basil", "helps", "pepper") == "basil helps pepper";
    assert take_out_of_bed("tomato", "2", 1) == "took 1 tomato out of bed 2";
    assert '"count": 2' in kept();
    assert remove_bed_from_garden("2") == "removed bed 2 and the 2 plants in it";
}

test "planting next to a bad neighbour waits for a yes" {
    start("harm.json");
    add_bed_to_garden("1", 6);
    plant_in_bed("tomato", "1", 1, "", False);
    before = kept();
    said = plant_in_bed("fennel", "1", 1, "", False);
    assert said.startswith("NOT PLANTED"), said;
    assert "fennel harms tomato" in said;
    assert kept() == before;
    assert plant_in_bed("fennel", "1", 1, "", True).startswith("planted 1 fennel");
}

test "the reading actions answer without changing anything" {
    start("reads.json");
    add_bed_to_garden("1", 10);
    plant_in_bed("basil", "1", 1, "2026-05-01", False);
    plant_in_bed("tomato", "1", 2, "2026-05-01", False);
    before = kept();
    assert "bed 1: 3 of 10 places used" in show_beds();
    assert "tomato" in show_plants();
    assert "basil helps tomato" in show_pairs();
    assert "bed 1: 1 basil" in needs_water_on("2026-05-03");
    assert "Nothing is ready" in ready_to_harvest_on("2026-05-02");
    assert "Good there" in what_can_go_in("1");
    assert "2 tomato in bed 1" in affected_if_removed("basil", "");
    assert kept() == before;
}

test "a wrong name is an error the assistant is told of" {
    start("wrong.json");
    try {
        plant_in_bed("tomato", "9", 1, "", False);
        assert False, "no error";
    } except BadName as e {
        assert "no bed called '9'" in str(e);
    }
}
