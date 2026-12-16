import os;

def fresh(name: str) {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], name + ".json");
    if os.path.exists(path) {
        os.remove(path);
    }
    load_garden(path);
}

test "the tools read the garden" {
    fresh("t1");
    make_bed("Bed 1", 4);
    assert "Bed 1: 0 of 4" in list_beds();
    assert "basil helps tomato" in list_pairs();
    assert "tomato:" in list_plants();
    assert "room for 4 more" in bed_options("bed 1");
}

test "planting next to harm waits for the user's yes" {
    fresh("t2");
    make_bed("Bed 2", 6);
    assert put_plants("potato", "bed 2", 1, False).startswith("Planted");
    said = put_plants("tomato", "bed 2", 3, False);
    assert said.startswith("NOT PLANTED"), said;
    assert "ask" in said;
    assert len(plantings()) == 1;
    assert put_plants("tomato", "bed 2", 3, True).startswith("Planted");
    assert len(plantings()) == 2;
}

test "changing tools change only what they name" {
    fresh("t3");
    make_bed("A", 6);
    make_bed("B", 6);
    put_plants("carrot", "A", 2, False);
    put_plants("onion", "B", 1, False);
    mark_watered("A");
    assert take_plants("carrot", "A", 1) == "Took 1 carrot out of A.";
    assert [(plant_of(p).name, p.count) for p in plantings()] == [("carrot", 1), ("onion", 1)];
    teach_plant("kale", 3, 55);
    teach_pair("kale", "helps", "onion");
    assert "kale helps onion" in list_pairs();
    drop_bed("A");
    assert [b.name for b in beds()] == ["B"];
}

test "every tool that changes the garden is named as one" {
    names = [t.name for t in TOOLS];
    for c in CHANGES {
        assert c in names, c;
    }
    assert "list_beds" not in CHANGES and "water_due" not in CHANGES;
}

test "the key is read from a .env file, and only that key" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "test.env");
    with open(path, "w") as f {
        f.write("ANTHROPIC_API_KEY=not-this\nexport OPENAI_API_KEY=\"sk-test\"\nOTHER=x\n");
    }
    assert key_from_env_file(path) == "sk-test";
    assert key_from_env_file(path + ".missing") == "";
}
