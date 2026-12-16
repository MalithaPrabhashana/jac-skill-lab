def sample -> Garden {
    g = new_garden();
    add_bed(g, "bed 1", 10);
    add_bed(g, "bed 2", 10);
    add_bed(g, "sisters", 10);
    plant(g, "bed 2", "basil", 1, "2026-05-01");
    plant(g, "bed 2", "tomato", 2, "2026-05-01");
    plant(g, "bed 2", "carrot", 2, "2026-05-10");
    plant(g, "bed 2", "onion", 1, "2026-05-10");
    plant(g, "bed 2", "lettuce", 1, "2026-05-12");
    plant(g, "bed 1", "tomato", 3, "2026-05-01");
    plant(g, "bed 1", "carrot", 1, "2026-05-01");
    plant(g, "sisters", "bean", 2, "2026-05-01");
    plant(g, "sisters", "corn", 2, "2026-05-01");
    plant(g, "sisters", "squash", 2, "2026-05-01");
    return g;
}

def names(found: list[PlantingView]) -> list[str] {
    return sorted([f"{v.plant}@{v.bed}" for v in found]);
}

test "what needs water: due when its days since watering have passed" {
    g = new_garden();
    add_bed(g, "bed 1", 10);
    plant(g, "bed 1", "basil", 1, "2026-05-01");
    plant(g, "bed 1", "garlic", 1, "2026-05-01");
    assert needs_water(g, "2026-05-02") == [];
    due = needs_water(g, "2026-05-03");
    assert [(d.plant, d.days_late) for d in due] == [("basil", 0)];
    due = needs_water(g, "2026-05-08");
    assert sorted([(d.plant, d.days_late) for d in due]) == [("basil", 5), ("garlic", 1)];
    mark_watered(g, "bed 1", "basil", "2026-05-08");
    assert [d.plant for d in needs_water(g, "2026-05-08")] == ["garlic"];
}

test "what is ready to harvest" {
    g = new_garden();
    add_bed(g, "bed 1", 10);
    plant(g, "bed 1", "basil", 1, "2026-05-01");
    plant(g, "bed 1", "tomato", 1, "2026-05-01");
    assert ready_to_harvest(g, "2026-05-30") == [];
    ready = ready_to_harvest(g, "2026-05-31");
    assert [(h.plant, h.ready_on) for h in ready] == [("basil", "2026-05-31")];
    assert len(ready_to_harvest(g, "2026-07-15")) == 2;
}

test "what fits a bed: helpers first, clashes apart, nothing already there" {
    g = new_garden();
    add_bed(g, "bed 1", 5);
    plant(g, "bed 1", "tomato", 2, "2026-05-01");
    plant(g, "bed 1", "onion", 1, "2026-05-01");
    fit = what_fits(g, "bed 1");
    assert fit.room_left == 2;
    good = " ".join(fit.good);
    assert "basil (basil helps tomato)" in fit.good;
    assert "marigold helps tomato" in good and "tomato helps carrot" in good;
    assert "onion helps lettuce" in good;
    assert "potato (tomato harms potato)" in fit.bad;
    assert "bean (bean harms onion)" in fit.bad;
    assert "corn" in fit.neutral;
    every = fit.good + fit.neutral + fit.bad;
    assert not [x for x in every if x.startswith("tomato") or x.startswith("onion")];
    assert len(every) == len(BUILT_IN_PLANTS) - 2;
}

test "removing a plant affects what it helps, and what those help, each once" {
    g = sample();
    got = names(affected_by(g, "basil"));
    assert got == ["carrot@bed 2", "lettuce@bed 2", "onion@bed 2", "tomato@bed 2"], f"got {got}";
}

test "help only reaches plants in the same bed" {
    g = sample();
    assert names(affected_by(g, "tomato", "bed 1")) == ["carrot@bed 1"];
    assert names(affected_by(g, "tomato")) == [
        "carrot@bed 1",
        "carrot@bed 2",
        "lettuce@bed 2",
        "onion@bed 2",
    ];
}

test "a cycle of helpers ends, without listing the removed plant" {
    g = sample();
    assert names(affected_by(g, "bean")) == ["corn@sisters", "squash@sisters"];
    assert names(affected_by(g, "squash")) == ["bean@sisters", "corn@sisters"];
}

test "a plant that helps nothing there affects nothing" {
    g = sample();
    assert affected_by(g, "lettuce") == [];
    assert affected_by(g, "basil", "bed 1") == [];
    try {
        affected_by(g, "kale");
        assert False, "kale is not a plant";
    } except WrongName {}
}

test "the Affected walker lists each planting it reaches once" {
    g = new_garden();
    add_bed(g, "bed 1", 10);
    plant(g, "bed 1", "carrot", 1, "2026-05-01");
    plant(g, "bed 1", "onion", 1, "2026-05-01");
    plant(g, "bed 1", "onion", 1, "2026-05-02");
    assert names(affected_by(g, "carrot")) == ["onion@bed 1", "onion@bed 1"];
    assert len(affected_by(g, "onion")) == 1;
}
