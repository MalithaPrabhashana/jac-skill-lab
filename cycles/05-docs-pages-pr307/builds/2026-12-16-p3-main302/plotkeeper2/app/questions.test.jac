def chain_garden {
    seed_builtin();
    add_bed("bed 1", 20);
    add_bed("bed 2", 20);
    plant_in("bed 1", "basil", 2, "2026-05-01");
    plant_in("bed 1", "tomato", 3, "2026-05-01");
    plant_in("bed 1", "carrot", 4, "2026-05-01");
    plant_in("bed 1", "onion", 1, "2026-05-01");
    plant_in("bed 1", "lettuce", 1, "2026-05-01");
    plant_in("bed 2", "tomato", 2, "2026-05-01");
    plant_in("bed 2", "carrot", 2, "2026-05-01");
}

def names(ps: list[Planting]) -> list[str] {
    return sorted([f"{bed_of(p).name}/{plant_of(p).name}" for p in ps]);
}

test "removing a plant affects what it helps, and what those help, each once" {
    chain_garden();
    w = affected_by("basil");
    assert names(w.found) == ["bed 1/carrot", "bed 1/onion", "bed 1/tomato"];
    assert len(w.found) == len(set([jid(p) for p in w.found]));
    assert w.via[jid(w.found[0])] == "basil";
}

test "help spreads only within a bed, and never back to what is removed" {
    chain_garden();
    assert names(affected_by("tomato").found) == ["bed 1/carrot", "bed 1/onion", "bed 2/carrot"];
    assert names(affected_by("tomato", "bed 2").found) == ["bed 2/carrot"];
    assert names(affected_by("carrot", "bed 1").found) == ["bed 1/onion"];
    assert affected_by("lettuce").found == [];
}

test "asking about a plant that is not planted names it" {
    chain_garden();
    try {
        affected_by("dill");
        assert False, "dill is not planted";
    } except UnknownName {}
    try {
        affected_by("basil", "bed 2");
        assert False, "no basil in bed 2";
    } except UnknownName {}
    assert "affects 3 plantings" in impact_text("basil");
}

test "a planting needs water once its days between watering have passed" {
    seed_builtin();
    add_bed("bed 1", 10);
    plant_in("bed 1", "tomato", 1, "2026-05-01");
    plant_in("bed 1", "onion", 1, "2026-05-01");
    assert needs_water(parse_day("2026-05-01")) == [];
    assert names(needs_water(parse_day("2026-05-03"))) == ["bed 1/tomato"];
    assert names(needs_water(parse_day("2026-05-05"))) == ["bed 1/onion", "bed 1/tomato"];
    mark_watered("bed 1", "tomato", "2026-05-05");
    assert names(needs_water(parse_day("2026-05-05"))) == ["bed 1/onion"];
    assert needs_water(parse_day("2026-04-01")) == [];
    assert "Nothing needs water" in water_text("2026-05-01");
}

test "a planting is ready once its days to harvest have passed" {
    seed_builtin();
    add_bed("bed 1", 10);
    plant_in("bed 1", "radish", 1, "2026-05-01");
    plant_in("bed 1", "tomato", 1, "2026-05-01");
    assert ready_to_harvest(parse_day("2026-05-25")) == [];
    assert names(ready_to_harvest(parse_day("2026-05-26"))) == ["bed 1/radish"];
    assert len(ready_to_harvest(parse_day("2026-07-15"))) == 2;
    assert "Ready to harvest on 2026-05-26" in harvest_text("2026-05-26");
}

test "what fits a bed depends on what is there" {
    seed_builtin();
    add_bed("bed 1", 10);
    plant_in("bed 1", "tomato", 2, "2026-05-01");
    fits = {f.plant: f for f in what_fits("bed 1")};
    assert fits["basil"].verdict == "good" and fits["basil"].reasons == ["helps tomato"];
    assert fits["carrot"].verdict == "good" and fits["carrot"].reasons == ["helped by tomato"];
    assert fits["lettuce"].verdict == "fine";
    assert fits["fennel"].verdict == "keep out";
    assert fits["potato"].reasons == ["potato harms tomato", "tomato harms potato"];
    assert "room for 8 more" in fits_text("bed 1");
}

test "an empty bed takes anything" {
    seed_builtin();
    add_bed("bed 1", 2);
    assert all([f.verdict == "fine" for f in what_fits("bed 1")]);
}

test "the listings name what is there" {
    seed_builtin();
    assert "No beds yet" in beds_text();
    add_bed("bed 1", 5);
    plant_in("bed 1", "tomato", 2, "2026-05-01");
    assert "bed 1: 2 of 5 places used" in beds_text();
    assert "basil helps tomato" in pairs_text("tomato");
    assert "onion harms bean" not in pairs_text("tomato");
    assert "tomato" in plants_text();
}
