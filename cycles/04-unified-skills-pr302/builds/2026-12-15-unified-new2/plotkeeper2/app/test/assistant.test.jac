import os;
import json;

def fresh(tag: str) -> str {
    folder = os.path.join(os.environ.get("NEOJAC_TEST_DIR", "."), "assistant-" + tag);
    os.makedirs(folder, exist_ok=True);
    path = os.path.join(folder, "plotkeeper.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    open_garden(path);
    return path;
}

def kept_beds(path: str) -> list[str] {
    with open(path) as f {
        data = json.load(f);
    }
    return [str(b["name"]) for b in data["beds"]];
}

test "tools that change the garden write it to its file at once" {
    path = fresh("keep");
    assert add_bed("bed 1", 4) == "added bed 1 with room for 4";
    assert kept_beds(path) == ["bed 1"];
    next_turn();
    assert plant("tomatoes", "1", 3).startswith("planted 3");
    assert [v.plantings for v in look_at_garden()][0][0].startswith("3 tomato");
    assert remove_bed("bed 1") == "removed bed 1 and its 1 planting(s)";
    assert kept_beds(path) == [];
}

test "planting next to a harmful plant waits for the gardener's answer" {
    fresh("ask");
    add_bed("bed 1", 10);
    next_turn();
    plant("tomato", "bed 1", 2);
    next_turn();
    try {
        plant("potato", "bed 1", 1, "", True);
        assert False, "anyway with no warning before must be refused";
    } except Harmful as e {
        assert "ask whether to plant it anyway" in str(e);
    }
    try {
        plant("potato", "bed 1", 1, "", True);
        assert False, "anyway in the same turn as the warning must be refused";
    } except Harmful {}
    assert len(look_at_garden()[0].plantings) == 1, "nothing planted yet";
    next_turn();
    assert plant("potato", "bed 1", 1, "", True).startswith("planted 1");
    assert len(look_at_garden()[0].plantings) == 2;
}

test "a warning is needed again after planting anyway" {
    fresh("again");
    add_bed("bed 1", 10);
    plant("tomato", "bed 1", 1);
    try {
        plant("fennel", "bed 1", 1);
        assert False, "no error";
    } except Harmful {}
    next_turn();
    plant("fennel", "bed 1", 1, "", True);
    next_turn();
    try {
        plant("fennel", "bed 1", 1, "", True);
        assert False, "the earlier yes was used up";
    } except Harmful {}
}

test "a tool given a wrong name fails, for the model to say so" {
    fresh("wrong");
    try {
        plant("tomato", "bed 5", 1);
        assert False, "no error";
    } except UnknownName as e {
        assert "bed 5" in str(e);
    }
    try {
        companions("dragonfruit");
        assert False, "no error";
    } except UnknownName {}
}

test "the reading tools answer the questions" {
    fresh("read");
    add_bed("bed 1", 10);
    plant("onion", "bed 1", 1, "2026-01-01");
    plant("carrot", "bed 1", 1, "2026-01-01");
    plant("tomato", "bed 1", 1, "2026-01-01");
    assert what_is_affected("onion") == [
        "1 carrot in bed 1 (planted 2026-01-01)",
        "1 tomato in bed 1 (planted 2026-01-01)",
    ];
    assert len(what_needs_water("2026-01-02")) == 0;
    assert len(what_needs_water("2026-01-05")) == 3;
    assert len(what_is_ready("2026-03-11")) == 0;
    assert len(what_is_ready("2026-03-12")) == 2, "carrot and tomato, not onion";
    assert what_fits("bed 1").free == 7;
    assert "tomato" in [p.name for p in list_plants()];
    assert record_watering("bed 1", "", "2026-01-05").startswith("watered: ");
    assert len(what_needs_water("2026-01-05")) == 0;
}
