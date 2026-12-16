import os;

def fresh(name: str) {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], name);
    if os.path.exists(path) {
        os.remove(path);
    }
    open_garden(path);
}

def names(found: list[Planting]) -> list[str] {
    return [f"{plant_of(p).name}@{bed_of(p).name}" for p in found];
}

test "what needs water: due today and overdue, not watered recently" {
    fresh("water.json");
    add_bed("bed 1", 10);
    plant_in("bed 1", "tomato", 1, date(2026, 6, 1), False);
    plant_in("bed 1", "onion", 1, date(2026, 6, 1), False);
    plant_in("bed 1", "garlic", 1, date(2026, 6, 4), False);
    assert names(needs_water(date(2026, 6, 2))) == [];
    assert names(needs_water(date(2026, 6, 3))) == ["tomato@bed 1"];
    assert names(needs_water(date(2026, 6, 5))) == ["tomato@bed 1", "onion@bed 1"];
    water("bed 1", "tomato", date(2026, 6, 5));
    assert names(needs_water(date(2026, 6, 5))) == ["onion@bed 1"];
    text = describe_water(date(2026, 6, 6));
    assert "1 onion in bed 1" in text and "1 day overdue" in text;
}

test "what is ready to harvest" {
    fresh("harvest.json");
    add_bed("bed 1", 10);
    plant_in("bed 1", "radish", 4, date(2026, 6, 1), False);
    plant_in("bed 1", "carrot", 4, date(2026, 6, 1), False);
    assert names(ready_to_harvest(date(2026, 6, 25))) == [];
    assert names(ready_to_harvest(date(2026, 6, 26))) == ["radish@bed 1"];
    assert names(ready_to_harvest(date(2026, 8, 10))) == ["radish@bed 1", "carrot@bed 1"];
    assert "2026-06-26" in describe_harvest(date(2026, 6, 2));
}

test "nothing planted: nothing to water or harvest" {
    fresh("empty.json");
    assert describe_water(date(2026, 6, 1)) == "Nothing is planted, so nothing needs water.";
    assert describe_harvest(date(2026, 6, 1))
        == "Nothing is planted, so nothing is ready to harvest.";
}

test "what fits in a bed leaves out clashes and puts companions first" {
    fresh("fits.json");
    add_bed("bed 2", 10);
    plant_in("bed 2", "tomato", 3, date(2026, 6, 1), False);
    plant_in("bed 2", "onion", 2, date(2026, 6, 1), False);
    fits = what_fits("bed 2");
    fitting = [f.plant for f in fits];
    for kept in ["fennel", "potato", "bean", "pea"] {
        assert kept not in fitting, kept;
    }
    assert sorted(clashing_plants("bed 2")) == ["bean", "fennel", "pea", "potato"];
    best = fits[0];
    assert best.plant == "carrot", best.plant;
    assert sorted(best.friends) == ["helped by onion", "helped by tomato", "helps onion"];
    assert "basil" in [f.plant for f in fits if f.friends];
    text = describe_fits("bed 2");
    assert "room for 5 more plants" in text;
    assert "fennel (fennel harms tomato)" in text;
}

test "removing a plant affects what it helps, and what those help, once each" {
    fresh("affected.json");
    add_bed("bed 2", 20);
    add_bed("bed 1", 20);
    plant_in("bed 2", "basil", 2, date(2026, 6, 1), False);
    plant_in("bed 2", "tomato", 3, date(2026, 6, 1), False);
    plant_in("bed 2", "carrot", 4, date(2026, 6, 1), False);
    plant_in("bed 2", "onion", 2, date(2026, 6, 1), False);
    plant_in("bed 2", "lettuce", 2, date(2026, 6, 1), False);
    plant_in("bed 1", "basil", 1, date(2026, 6, 1), False);
    plant_in("bed 1", "pepper", 2, date(2026, 6, 1), False);
    plant_in("bed 1", "carrot", 2, date(2026, 6, 1), False);
    walk = affected_by("basil", "");
    got = names(walk.found);
    assert sorted(got)
        == sorted(["tomato@bed 2", "carrot@bed 2", "onion@bed 2", "pepper@bed 1"]), f"{got}";
    assert len(got) == len(set(got));
    assert "lettuce@bed 2" not in got;
    assert "carrot@bed 1" not in got;
    via = {f"{plant_of(p).name}@{bed_of(p).name}": walk.via[jid(p)] for p in walk.found};
    assert via["carrot@bed 2"] == "tomato" and via["onion@bed 2"] == "carrot";
    assert names(affected_by("basil", "bed 1").found) == ["pepper@bed 1"];
    assert names(affected_by("onion", "").found) == ["carrot@bed 2"];
}

test "removing what helps nothing, or is not planted, affects nothing" {
    fresh("nothing.json");
    add_bed("bed 1", 5);
    plant_in("bed 1", "lettuce", 1, date(2026, 6, 1), False);
    assert affected_by("lettuce", "").found == [];
    assert "affects nothing" in describe_affected("lettuce", "");
    assert "not planted anywhere" in describe_affected("fennel", "");
    try {
        describe_affected("triffid", "");
        assert False, "no error";
    } except UnknownName {}
}
