import os;
import shutil;

def garden_here(name: str) -> str {
    made = os.path.join(os.environ["NEOJAC_TEST_DIR"], name);
    shutil.rmtree(made, ignore_errors=True);
    os.makedirs(made);
    open_garden(os.path.join(made, "plotkeeper.json"), date(2026, 5, 1));
    create_bed("bed 1", 6);
    return GARDEN_AT;
}

def kept(path: str) -> str {
    with open(path, encoding="utf-8") as f {
        return f.read();
    }
}

test "the planting tool refuses a harmful neighbour without go_ahead" {
    path = garden_here("harm");
    assert plant_in_bed("bed 1", "tomatoes", 2, False).startswith("Planted 2 tomatoes");
    before = kept(path);
    answer = plant_in_bed("bed 1", "potato", 1, False);
    assert answer.startswith("NOT PLANTED") and "potato harms tomato" in answer;
    assert kept(path) == before;
    assert plant_in_bed("bed 1", "potato", 1, True).startswith("Planted 1 potato");
    assert "potato" in look_at_garden();
}

test "changing tools save the garden, reading tools do not" {
    path = garden_here("saves");
    before = kept(path);
    for answer in [
        look_at_garden(),
        list_plants(),
        list_pairs("basil"),
        needing_water(),
        ready_for_harvest(),
        what_can_go_in("bed 1"),
    ] {
        assert answer;
    }
    assert kept(path) == before;
    create_plant("kale", 3, 55);
    record_pair("kale", "helps", "onion");
    plant_in_bed("1", "kale", 2, False);
    record_watering("bed 1", "");
    text = kept(path);
    assert "\"other\": \"onion\"" in text;
    assert "2 kales" in look_at_garden();
}

test "a tool given a wrong name raises, and the garden is unchanged" {
    path = garden_here("names");
    before = kept(path);
    for call in [
        lambda { plant_in_bed("bed 9", "tomato", 1, False); },
        lambda { plant_in_bed("bed 1", "kale", 1, False); },
        lambda { take_out("bed 1", "tomato", 0); },
        lambda { delete_bed("bed 7"); },
    ] {
        failed = "";
        try {
            call();
        } except Exception as e {
            failed = str(e);
        }
        assert failed.startswith("there is no"), failed;
    }
    assert kept(path) == before;
}

test "the removal question reads through the tools" {
    garden_here("removal");
    plant_in_bed("bed 1", "basil", 1, False);
    plant_in_bed("bed 1", "tomato", 2, False);
    assert "2 tomatoes" in if_removed("basil", "");
    assert "affects no other planting" in if_removed("tomato", "bed 1");
}

test "the tools are described for the model" {
    named = [t.name for t in TOOLS];
    assert "plant_in_bed" in named and "needing_water" in named and "if_removed" in named;
    for t in TOOLS {
        assert t.doc, f"{t.name} has no description";
    }
    planting = [t for t in TOOLS if t.name == "plant_in_bed"][0];
    assert "go_ahead" in str(planting.schema);
    assert not [t for t in TOOLS if t.name == "look_at_garden"][0].alone;
    assert [t for t in TOOLS if t.name == "take_out"][0].alone;
}

test "the rules give today's date and ask before harm" {
    said = rules(date(2026, 5, 1));
    assert "2026-05-01" in said;
    assert "go_ahead true only after the user says yes" in said;
    assert "ask which bed" in said;
}
