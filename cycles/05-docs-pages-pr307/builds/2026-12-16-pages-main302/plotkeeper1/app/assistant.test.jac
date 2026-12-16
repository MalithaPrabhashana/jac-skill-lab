import os;

def fresh_garden(name: str) -> str {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], name);
    if os.path.exists(path) {
        os.remove(path);
    }
    open_garden(path, "2026-05-01");
    return path;
}

test "the assistant's tools change the garden and keep it in the file" {
    path = fresh_garden("tools-keep.json");
    assert new_bed("bed 2", 6) == "added bed 2 with room for 6";
    assert put_plants("2", "tomatoes", 3) == "planted 3 tomato in bed 2 on 2026-05-01";
    kept = list_beds(load_garden(path));
    assert kept[0].name == "bed 2" and kept[0].used == 3;
    assert record_watering("bed 2").startswith("watered tomato in bed 2");
    assert take_out("bed 2", "tomato", 1) == "took 1 tomato out of bed 2";
    assert list_beds(load_garden(path))[0].used == 2;
}

test "planting next to a plant it harms asks first, and changes nothing until confirmed" {
    path = fresh_garden("tools-clash.json");
    new_bed("bed 2", 6);
    put_plants("bed 2", "tomato", 2);
    said = put_plants("bed 2", "potato", 3);
    assert said.startswith("NOT PLANTED"), said;
    assert "tomato harms potato" in said and "confirmed=true" in said;
    assert list_beds(load_garden(path))[0].used == 2;
    assert show_garden()[0].used == 2;
    assert put_plants("bed 2", "potato", 3, confirmed=True).startswith("planted 3 potato");
    assert list_beds(load_garden(path))[0].used == 5;
}

test "the reading tools answer the garden's questions" {
    fresh_garden("tools-read.json");
    new_bed("bed 1", 9);
    put_plants("bed 1", "basil", 1);
    put_plants("bed 1", "tomato", 2);
    put_plants("bed 1", "carrot", 1);
    assert len(known_plants()) >= 16;
    assert len(companion_pairs()) >= 10;
    assert watering_due() == [];
    assert harvest_due() == [];
    assert [v.plant for v in removal_impact("basil")] == ["tomato", "carrot"];
    fit = bed_options("bed 1");
    assert fit.room_left == 5 and "potato (tomato harms potato)" in fit.bad;
}

test "a tool given a wrong name raises, which the model is told" {
    fresh_garden("tools-wrong.json");
    try {
        put_plants("bed 7", "tomato", 1);
        assert False, "there is no bed 7";
    } except WrongName {}
}

test "the assistant is given every tool, and only the reading ones may run together" {
    names = [t.name for t in TOOLS];
    assert len(names) == 14 and len(set(names)) == 14;
    together = sorted([t.name for t in TOOLS if not t.alone]);
    assert together == [
        "companion_pairs",
        "harvest_due",
        "known_plants",
        "show_garden",
        "watering_due",
    ], f"got {together}";
}

test "chat without a key says so and ends with status 2, without calling a model" {
    if "OPENAI_API_KEY" in os.environ {
        del os.environ["OPENAI_API_KEY"];
    }
    if "JAC_LLM_KEY" in os.environ {
        del os.environ["JAC_LLM_KEY"];
    }
    assert chat(os.path.join(os.environ["NEOJAC_TEST_DIR"], "no-key.json")) == 2;
}
