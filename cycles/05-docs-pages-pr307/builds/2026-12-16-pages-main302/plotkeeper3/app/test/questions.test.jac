test "what needs water today" {
    seed();
    add_bed("bed 1", 6);
    put("tomato", "bed 1", 1, "2026-05-01", False);
    put("garlic", "bed 1", 1, "2026-05-01", False);
    assert [d.plant for d in needs_water("2026-05-02")] == [];
    due = needs_water("2026-05-04");
    assert [(d.plant, d.days_late) for d in due] == [("tomato", 1)];
    record_watering("bed 1", "tomato", "2026-05-04");
    assert needs_water("2026-05-04") == [];
    assert sorted([d.plant for d in needs_water("2026-05-06")]) == ["garlic", "tomato"];
}

test "what is ready to harvest" {
    seed();
    add_bed("bed 1", 6);
    put("radish", "bed 1", 3, "2026-05-01", False);
    put("tomato", "bed 1", 1, "2026-05-01", False);
    assert ready_to_harvest("2026-05-25") == [];
    ready = ready_to_harvest("2026-05-26");
    assert [(r.plant, r.count, r.days_over) for r in ready] == [("radish", 3, 0)];
}

test "what fits a bed, given what is there" {
    seed();
    add_bed("bed 1", 5);
    put("tomato", "bed 1", 2, "2026-05-01", False);
    fit = fits("bed 1");
    assert fit.room_left == 3;
    good = [c.plant for c in fit.good];
    assert "potato" not in good and "fennel" not in good and "cabbage" not in good;
    assert "carrot" in good;
    assert good[0] in ["basil", "marigold", "asparagus"];
    assert [c.friends for c in fit.good if c.plant == "basil"] == [["tomato"]];
    assert len(fit.blocked) == 3;
}

test "removing a plant reaches every planting it helps, and those they help" {
    seed();
    add_bed("bed 1", 10);
    add_bed("bed 2", 10);
    put("marigold", "bed 1", 1, "2026-05-01", False);
    put("tomato", "bed 1", 2, "2026-05-01", False);
    put("asparagus", "bed 1", 1, "2026-05-01", False);
    put("bean", "bed 1", 1, "2026-05-01", False);
    put("corn", "bed 1", 1, "2026-05-01", False);
    put("squash", "bed 1", 1, "2026-05-01", False);
    put("lettuce", "bed 1", 1, "2026-05-01", False);
    put("tomato", "bed 2", 1, "2026-05-01", False);
    links = affected("marigold", "");
    names = [kind_of(l.planting).name for l in links];
    assert sorted(names) == ["asparagus", "bean", "corn", "squash", "tomato"];
    assert len(names) == len(set(names));
    assert all([bed_of(l.planting).name == "bed 1" for l in links]);
    assert [l.helper for l in links if kind_of(l.planting).name == "squash"] == ["corn"];
}

test "a cycle of helpers lists each planting once" {
    seed();
    add_bed("bed 1", 10);
    put("basil", "bed 1", 1, "2026-05-01", False);
    put("tomato", "bed 1", 1, "2026-05-01", False);
    put("asparagus", "bed 1", 1, "2026-05-01", False);
    names = [kind_of(l.planting).name for l in affected("basil", "")];
    assert names == ["tomato", "asparagus"];
    assert [kind_of(l.planting).name for l in affected("tomato", "")] == ["asparagus"];
}

test "removing a plant only in one bed, or one not planted" {
    seed();
    add_bed("bed 1", 10);
    add_bed("bed 2", 10);
    put("basil", "bed 1", 1, "2026-05-01", False);
    put("tomato", "bed 1", 1, "2026-05-01", False);
    put("basil", "bed 2", 1, "2026-05-01", False);
    put("tomato", "bed 2", 1, "2026-05-01", False);
    assert len(affected("basil", "")) == 2;
    only = affected("basil", "bed 2");
    assert len(only) == 1 and bed_of(only[0].planting).name == "bed 2";
    assert affected("onion", "") == [];
}
