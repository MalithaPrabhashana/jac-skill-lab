test "what needs water is what has gone its days without" {
    seed_garden();
    add_bed("bed 1", 10);
    plant_in("tomato", "bed 1", 2, "2026-05-01");
    plant_in("onion", "bed 1", 1, "2026-05-01");
    assert needs_water(date(2026, 5, 2)) == [];
    due = needs_water(date(2026, 5, 3));
    assert [(d.plant, d.count, d.days_late) for d in due] == [("tomato", 2, 0)];
    due = needs_water(date(2026, 5, 6));
    assert [(d.plant, d.days_late) for d in due] == [("tomato", 3), ("onion", 1)];
    water("bed 1", "", "2026-05-06");
    assert needs_water(date(2026, 5, 6)) == [];
}

test "what is ready to harvest is what has had its days" {
    seed_garden();
    add_bed("bed 1", 10);
    plant_in("basil", "bed 1", 1, "2026-05-01");
    plant_in("tomato", "bed 1", 2, "2026-05-01");
    assert ready_to_harvest(date(2026, 5, 30)) == [];
    ready = ready_to_harvest(date(2026, 5, 31));
    assert [(r.plant, r.days_ready) for r in ready] == [("basil", 0)];
    ready = ready_to_harvest(date(2026, 7, 20));
    assert [(r.plant, r.count, r.days_ready) for r in ready] == [
        ("basil", 1, 50),
        ("tomato", 2, 5),
    ];
}

test "what fits a bed sorts plants into good, fine and avoid" {
    seed_garden();
    add_bed("bed 1", 5);
    plant_in("tomato", "bed 1", 2, "2026-05-01");
    a = what_fits("bed 1");
    assert a.room_left == 3;
    good = {c.plant: c.why for c in a.good};
    assert good["basil"] == "helps the tomato";
    assert good["marigold"] == "helps the tomato";
    assert [c.plant for c in a.avoid] == ["potato"];
    assert "carrot" in a.fine and "potato" not in a.fine;
    assert len(a.good) + len(a.fine) + len(a.avoid) == len(all_plants());
}

test "an empty bed has nothing to avoid" {
    seed_garden();
    add_bed("bed 1", 5);
    a = what_fits("bed 1");
    assert a.good == [] and a.avoid == [] and len(a.fine) == len(all_plants());
}

test "a removal reaches every planting down the chain, each once" {
    seed_garden();
    add_bed("bed 1", 12);
    add_bed("bed 2", 6);
    plant_in("marigold", "bed 1", 1, "2026-04-01");
    plant_in("bean", "bed 1", 3, "2026-04-01");
    plant_in("corn", "bed 1", 2, "2026-04-01");
    plant_in("squash", "bed 1", 2, "2026-04-01");
    plant_in("lettuce", "bed 1", 1, "2026-04-01");
    plant_in("marigold", "bed 2", 1, "2026-04-01");
    plant_in("tomato", "bed 2", 2, "2026-04-01");
    found = removal_affects("marigold");
    got = [(f.bed, f.plant, f.helped_by) for f in found];
    assert sorted(got) == [
        ("bed 1", "bean", "marigold"),
        ("bed 1", "corn", "bean"),
        ("bed 1", "squash", "bean"),
        ("bed 2", "tomato", "marigold"),
    ];
    assert len(set([(f.bed, f.plant) for f in found])) == len(found);
}

test "a removal follows a cycle without coming back" {
    seed_garden();
    add_bed("bed 1", 12);
    plant_in("bean", "bed 1", 3, "2026-04-01");
    plant_in("corn", "bed 1", 2, "2026-04-01");
    plant_in("squash", "bed 1", 2, "2026-04-01");
    got = [(f.plant, f.helped_by) for f in removal_affects("corn")];
    assert got == [("bean", "corn"), ("squash", "bean")];
}

test "a removal stays inside the beds the plant shares" {
    seed_garden();
    add_bed("bed 1", 6);
    add_bed("bed 2", 6);
    plant_in("basil", "bed 1", 1, "2026-04-01");
    plant_in("tomato", "bed 2", 2, "2026-04-01");
    assert removal_affects("basil") == [];
    plant_in("tomato", "bed 1", 1, "2026-04-01");
    assert [(f.bed, f.count) for f in removal_affects("basil")] == [("bed 1", 1)];
}

test "a removal can be of one bed's planting" {
    seed_garden();
    add_bed("bed 1", 6);
    add_bed("bed 2", 6);
    plant_in("marigold", "bed 1", 1, "2026-04-01");
    plant_in("bean", "bed 1", 1, "2026-04-01");
    plant_in("marigold", "bed 2", 1, "2026-04-01");
    plant_in("tomato", "bed 2", 1, "2026-04-01");
    assert [f.plant for f in removal_affects("marigold", "bed 2")] == ["tomato"];
    try {
        removal_affects("basil", "bed 1");
        assert False, "no error";
    } except NoSuchName {}
}
