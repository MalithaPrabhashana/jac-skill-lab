import from garden { NotFound, seed_garden, add_bed, add_plant, add_pair, plant, water }

test "a planting never watered needs water, one watered recently does not" {
    seed_garden();
    add_bed("1", 10);
    plant("tomato", "1", 2, date(2026, 5, 1));
    plant("onion", "1", 4, date(2026, 5, 1));
    due = needs_water(date(2026, 5, 1));
    assert sorted([d.plant for d in due]) == ["onion", "tomato"];
    water("1", "", date(2026, 5, 1));
    assert needs_water(date(2026, 5, 2)) == [];
    due = needs_water(date(2026, 5, 3));
    assert [d.plant for d in due] == ["tomato"];
    assert due[0].late == 0;
    due = needs_water(date(2026, 5, 8));
    assert sorted([(d.plant, d.late) for d in due]) == [("onion", 3), ("tomato", 5)];
}

test "a planting dated after the day asked about needs no water yet" {
    seed_garden();
    add_bed("1", 10);
    plant("tomato", "1", 2, date(2026, 6, 1));
    assert needs_water(date(2026, 5, 20)) == [];
    assert "Nothing needs water" in describe_water(date(2026, 5, 20));
}

test "a planting is ready to harvest once its days have passed" {
    seed_garden();
    add_bed("1", 10);
    plant("radish", "1", 6, date(2026, 5, 1));
    plant("tomato", "1", 2, date(2026, 5, 1));
    assert ready_to_harvest(date(2026, 5, 25)) == [];
    ready = ready_to_harvest(date(2026, 5, 26));
    assert [(r.plant, r.count, r.days) for r in ready] == [("radish", 6, 0)];
    ready = ready_to_harvest(date(2026, 7, 20));
    assert sorted([r.plant for r in ready]) == ["radish", "tomato"];
    assert "ready today" in describe_harvest(date(2026, 5, 26));
}

test "a bed's plan keeps out what harms or is harmed, and puts helpers first" {
    seed_garden();
    add_bed("1", 5);
    plant("tomato", "1", 2, date(2026, 5, 1));
    found = plan_bed("bed 1");
    assert found.room == 3;
    blocked = {b.plant: b.why for b in found.blocked};
    assert blocked["fennel"] == ["harms tomato"];
    assert blocked["potato"] == ["harms tomato", "is harmed by tomato"];
    fits = [f.plant for f in found.fits];
    assert "fennel" not in fits and "potato" not in fits;
    best = [f.plant for f in found.fits if f.score > 0];
    assert sorted(best) == ["basil", "garlic", "marigold"];
    assert fits[:3] == best;
    assert "carrot" in fits;
}

test "a full bed's plan says it is full" {
    seed_garden();
    add_bed("1", 1);
    plant("tomato", "1", 1, date(2026, 5, 1));
    assert "is full" in describe_fits("1");
}

test "removing a plant affects what it helps, and what those help, each once" {
    seed_garden();
    add_bed("three", 20);
    plant("squash", "three", 2, date(2026, 5, 1));
    plant("corn", "three", 3, date(2026, 5, 1));
    plant("bean", "three", 3, date(2026, 5, 1));
    plant("lettuce", "three", 1, date(2026, 5, 1));
    hits = affected_by("squash");
    assert [(h.plant, h.via, h.depth) for h in hits] == [
        ("corn", "squash", 1),
        ("bean", "corn", 2),
    ];
    hits = affected_by("bean");
    assert sorted([h.plant for h in hits]) == ["corn", "squash"];
    assert len(hits) == len(set([h.plant for h in hits]));
}

test "help reaches only plantings that share a bed" {
    seed_garden();
    add_bed("1", 10);
    add_bed("2", 10);
    plant("basil", "1", 1, date(2026, 5, 1));
    plant("tomato", "1", 2, date(2026, 5, 1));
    plant("tomato", "2", 2, date(2026, 5, 1));
    plant("pepper", "2", 1, date(2026, 5, 1));
    hits = affected_by("basil");
    assert [(h.bed, h.plant) for h in hits] == [("1", "tomato")];
    plant("basil", "2", 1, date(2026, 5, 1));
    assert len(affected_by("basil")) == 3;
    assert sorted([h.plant for h in affected_by("basil", "2")]) == ["pepper", "tomato"];
}

test "a long chain is followed to its end" {
    seed_garden();
    add_bed("1", 20);
    for name in ["a", "b", "c", "d", "e"] {
        add_plant(name, 2, 30);
    }
    add_pair("a", "b", True);
    add_pair("b", "c", True);
    add_pair("c", "d", True);
    add_pair("d", "e", True);
    add_pair("e", "b", True);
    for name in ["a", "b", "c", "d", "e"] {
        plant(name, "1", 1, date(2026, 5, 1));
    }
    hits = affected_by("a");
    assert [h.plant for h in hits] == ["b", "c", "d", "e"];
    assert [h.depth for h in hits] == [1, 2, 3, 4];
}

test "a plant that helps nothing planted affects nothing" {
    seed_garden();
    add_bed("1", 10);
    plant("fennel", "1", 1, date(2026, 5, 1));
    assert affected_by("fennel") == [];
    assert "affects no other planting" in describe_affected("fennel");
    try {
        affected_by("kale");
        assert False, "kale is not a plant";
    } except NotFound {}
}
