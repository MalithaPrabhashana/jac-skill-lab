import os;

def start(today_is: str) {
    open_garden(os.path.join(os.environ["NEOJAC_TEST_DIR"], "questions-unsaved"));
    set_today(today_is);
}

def names(found: list[Planting]) -> list[str] {
    return sorted([f"{bed_of(p).name}/{plant_of(p).name}" for p in found]);
}

test "what needs water today, and what is late" {
    start("2026-06-10");
    add_bed("A", 10);
    sow("A", "tomato", 2, "2026-06-08", False);
    sow("A", "onion", 1, "2026-06-08", False);
    sow("A", "lettuce", 1, "2026-06-09", False);
    assert names(needs_water()) == ["A/tomato"];
    assert "due today" in water_text();
    set_today("2026-06-12");
    assert names(needs_water()) == ["A/lettuce", "A/onion", "A/tomato"];
    assert "2 days late" in water_text();
    water_bed("A", "");
    assert needs_water() == [];
    assert water_text() == "Nothing needs water today.";
}

test "what is ready to harvest" {
    start("2026-07-01");
    add_bed("A", 10);
    sow("A", "radish", 1, "2026-06-06", False);
    sow("A", "lettuce", 1, "2026-06-06", False);
    assert names(ready_to_harvest()) == ["A/radish"];
    assert "ready since 2026-07-01" in harvest_text();
    set_today("2026-06-30");
    assert harvest_text() == "Nothing is ready to harvest today.";
}

test "what can go in a bed, given what is there" {
    start("2026-05-01");
    add_bed("A", 5);
    sow("A", "tomato", 2, "", False);
    text = fits_text("A");
    assert "room for 3 more" in text;
    good = text.split("Good choices: ")[1].split("\n")[0];
    out = text.split("Keep out: ")[1];
    assert "basil" in good and "marigold" in good;
    assert "potato" in out and "cabbage" in out;
    assert "potato" not in good;
    sow("A", "basil", 3, "", False);
    assert fits_text("A") == "A has room for 0 more.";
    try {
        fits_text("Z");
        assert False, "answered for a bed that is not there";
    } except UnknownName {}
}

test "removing a plant affects what it helps, and what those help, each once" {
    start("2026-05-01");
    add_bed("A", 20);
    add_bed("B", 20);
    sow("A", "onion", 1, "", False);
    sow("A", "carrot", 1, "", False);
    sow("A", "carrot", 2, "", False);
    sow("A", "tomato", 1, "", False);
    sow("A", "lettuce", 1, "", False);
    sow("B", "carrot", 1, "", False);
    sow("B", "tomato", 1, "", False);
    found = affected("onion", "");
    assert names(found) == ["A/carrot", "A/carrot", "A/tomato"];
    assert len(set([p.id for p in found])) == len(found);
    assert names(affected("carrot", "B")) == ["B/tomato"];
    assert names(affected("carrot", "")) == ["A/onion", "A/tomato", "B/tomato"];
    assert affected("lettuce", "") == [];
    assert "affects nothing else" in affected_text("lettuce", "");
}

test "a chain of help is followed however far it goes, and cycles end" {
    start("2026-05-01");
    add_bed("A", 20);
    add_plant("a", 1, 1);
    add_plant("b", 1, 1);
    add_plant("c", 1, 1);
    add_plant("d", 1, 1);
    add_pair("a", "helps", "b");
    add_pair("b", "helps", "c");
    add_pair("c", "helps", "d");
    add_pair("d", "helps", "b");
    add_pair("c", "helps", "a");
    for n in ["a", "b", "c", "d"] {
        sow("A", n, 1, "", False);
    }
    assert names(affected("a", "")) == ["A/b", "A/c", "A/d"];
    assert names(affected("d", "")) == ["A/a", "A/b", "A/c"];
}

test "asking about a plant that is not planted is a wrong name" {
    start("2026-05-01");
    add_bed("A", 5);
    for (plant_name, bed_name) in [("corn", ""), ("triffid", ""), ("onion", "Z")] {
        try {
            affected(plant_name, bed_name);
            assert False, f"answered for {plant_name} in {bed_name!r}";
        } except UnknownName {}
    }
}
