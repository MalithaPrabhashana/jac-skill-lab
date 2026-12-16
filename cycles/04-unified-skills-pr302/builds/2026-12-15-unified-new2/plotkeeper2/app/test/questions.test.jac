import os;

def fresh(tag: str) {
    folder = os.path.join(os.environ.get("NEOJAC_TEST_DIR", "."), "questions-" + tag);
    os.makedirs(folder, exist_ok=True);
    path = os.path.join(folder, "plotkeeper.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    open_garden(path);
}

def names(found: list[Planting]) -> list[str] {
    return sorted([f"{plant_of(p).name}@{bed_of(p).name}" for p in found]);
}

test "what needs water: days between watering since last watered" {
    fresh("water");
    make_bed("bed 1", 10);
    put("lettuce", "bed 1", 1, "2026-05-01");
    put("garlic", "bed 1", 1, "2026-05-01");
    assert names(needs_water("2026-05-01")) == [];
    assert names(needs_water("2026-05-02")) == ["lettuce@bed 1"];
    assert names(needs_water("2026-05-06")) == ["garlic@bed 1", "lettuce@bed 1"];
    water_bed("bed 1", "lettuce", "2026-05-06");
    assert names(needs_water("2026-05-06")) == ["garlic@bed 1"];
    assert water_due(plantings_in(find_bed("bed 1"))[0]) == "2026-05-06";
}

test "what is ready to harvest: days to harvest since planted" {
    fresh("harvest");
    make_bed("bed 1", 10);
    put("radish", "bed 1", 4, "2026-05-01");
    put("tomato", "bed 1", 1, "2026-05-01");
    assert names(ready_to_harvest("2026-05-25")) == [];
    assert names(ready_to_harvest("2026-05-26")) == ["radish@bed 1"];
    assert names(ready_to_harvest("2026-07-10")) == ["radish@bed 1", "tomato@bed 1"];
}

test "what fits a bed: helpers first, harmful plants kept out with why" {
    fresh("fits");
    make_bed("bed 1", 6);
    put("tomato", "bed 1", 2);
    fit = fits_in("1");
    assert fit.bed == "bed 1" and fit.free == 4;
    top = [f.plant for f in fit.fits[:3]];
    assert sorted(top) == ["basil", "carrot", "marigold"], str(top);
    assert fit.fits[0].helps == ["tomato"];
    kept = " / ".join(fit.kept_out);
    assert "fennel (fennel harms tomato)" in kept and "potato" in kept;
    assert "potato" not in [f.plant for f in fit.fits];
    assert "lettuce" in [f.plant for f in fit.fits];
}

test "companions of a plant" {
    fresh("companions");
    c = companions_of("tomatoes");
    assert c.plant == "tomato";
    assert "basil" in c.helped_by and "marigold" in c.helped_by;
    assert sorted(c.keep_away) == ["fennel", "potato"];
}

test "removing a plant affects what it helps, and on, within the bed" {
    fresh("chain");
    make_bed("bed 1", 10);
    make_bed("bed 2", 10);
    put("onion", "bed 1", 1);
    put("carrot", "bed 1", 2);
    put("tomato", "bed 1", 1);
    put("lettuce", "bed 1", 1);
    put("carrot", "bed 2", 1);
    put("tomato", "bed 2", 1);
    assert names(affected_by("onion")) == [
        "carrot@bed 1",
        "tomato@bed 1",
    ], "lettuce shares the bed but nothing in the chain helps it";
    assert names(affected_by("carrot", "bed 2")) == ["tomato@bed 2"];
    assert names(affected_by("carrot")) == ["tomato@bed 1", "tomato@bed 2"];
    assert names(affected_by("tomato")) == [];
    assert names(affected_by("basil")) == [], "nothing planted, nothing affected";
}

test "a cycle of helpers lists each planting once and never the one removed" {
    fresh("cycle");
    make_bed("bed 1", 10);
    put("bean", "bed 1", 1);
    put("corn", "bed 1", 1);
    put("squash", "bed 1", 1);
    found = affected_by("bean");
    assert names(found) == ["corn@bed 1", "squash@bed 1"];
    assert len(found) == len(set([jid(p) for p in found]));
    assert names(affected_by("squash")) == ["bean@bed 1", "corn@bed 1"];
}

test "asking about a plant in a bed where it is not is a wrong name" {
    fresh("wrong");
    make_bed("bed 1", 10);
    try {
        affected_by("bean", "bed 1");
        assert False, "no error";
    } except UnknownName {}
    try {
        fits_in("bed 7");
        assert False, "no error";
    } except UnknownName {}
}
