test "what needs water: plantings whose last watering is at least their interval ago" {
    seed();
    add_bed("bed 1", 10);
    sow("tomato", "bed 1", 3, "2026-06-01");
    sow("onion", "bed 1", 2, "2026-06-01");
    assert needs_water("2026-06-01") == [];
    due = needs_water("2026-06-03");
    assert [(d.plant, d.count, d.days, d.late) for d in due] == [("tomato", 3, 2, 0)];
    water("bed 1", "tomato", "2026-06-05");
    due = needs_water("2026-06-05");
    assert [(d.plant, d.late) for d in due] == [("onion", 0)];
    assert "onion x2" in show_water("2026-06-05");
    assert show_water("2026-06-01") == "Nothing needs water on 2026-06-01.";
}

test "what is ready to harvest: plantings at least their days to harvest old" {
    seed();
    add_bed("bed 1", 10);
    sow("radish", "bed 1", 4, "2026-06-01");
    sow("carrot", "bed 1", 2, "2026-06-01");
    assert ready_to_harvest("2026-06-28") == [];
    ready = ready_to_harvest("2026-06-29");
    assert [(r.plant, r.count, r.days_over) for r in ready] == [("radish", 4, 0)];
    assert len(ready_to_harvest("2026-08-10")) == 2;
    assert "radish x4" in show_harvest("2026-06-29");
}

test "what fits a bed leaves out plants that clash, helpful ones first" {
    seed();
    add_bed("bed 2", 8);
    sow("tomato", "bed 2", 3, "2026-06-01");
    names = [f.plant for f in fits("bed 2")];
    assert "fennel" not in names and "potato" not in names;
    assert "lettuce" in names and "tomato" in names;
    top = {f.plant for f in fits("bed 2")[:3]};
    assert top == {"basil", "marigold", "carrot"}, str(top);
    basil = [f for f in fits("bed 2") if f.plant == "basil"][0];
    assert basil.helps == ["tomato"] and basil.helped_by == [];
}

test "a full bed fits nothing" {
    seed();
    add_bed("bed 1", 2);
    sow("basil", "bed 1", 2, "2026-06-01");
    assert fits("bed 1") == [];
    assert show_fits("1") == "bed 1 is full (2/2).";
}

test "companions lists both directions of help and harm" {
    seed();
    c = companions("tomatoes");
    assert c.plant == "tomato";
    assert c.helps == ["carrot"];
    assert c.helped_by == ["basil", "marigold"];
    assert c.harms == [];
    assert c.harmed_by == ["fennel", "potato"];
}

test "removing a plant affects what it helps, what those help, and so on" {
    seed();
    add_bed("bed 2", 20);
    add_bed("bed 3", 20);
    for p in ["basil", "tomato", "carrot", "onion", "lettuce", "radish", "cucumber", "pepper"] {
        sow(p, "bed 2", 1, "2026-06-01");
    }
    sow("tomato", "bed 3", 1, "2026-06-01");
    sow("carrot", "bed 3", 2, "2026-06-01");
    hits = affected("basil");
    got = [(h.bed, h.plant, h.via) for h in hits];
    assert set(got) == {
        ("bed 2", "tomato", "basil"),
        ("bed 2", "pepper", "basil"),
        ("bed 2", "carrot", "tomato"),
        ("bed 2", "onion", "carrot"),
        ("bed 2", "lettuce", "onion"),
        ("bed 2", "radish", "lettuce"),
        ("bed 2", "cucumber", "radish"),
    }, str(got);
    assert len(got) == len(set(got));
    assert [(h.bed, h.plant) for h in affected("tomato") if h.bed == "bed 3"] == [
        ("bed 3", "carrot"),
    ];
}

test "a ring of helpers is listed once each and never lists the removed plant" {
    seed();
    add_bed("bed 1", 10);
    sow("bean", "bed 1", 1, "2026-06-01");
    sow("corn", "bed 1", 1, "2026-06-01");
    sow("squash", "bed 1", 1, "2026-06-01");
    sow("corn", "bed 1", 1, "2026-06-02");
    hits = affected("bean");
    plants = sorted([h.plant for h in hits]);
    assert plants == ["corn", "corn", "squash"], str(plants);
    assert "bean" not in plants;
}

test "a plant that helps nothing planted affects nothing" {
    seed();
    add_bed("bed 1", 10);
    sow("tomato", "bed 1", 1, "2026-06-01");
    assert affected("fennel") == [];
    assert show_affected("fennel") == "Removing fennel affects no other planting.";
    try {
        affected("triffid");
        assert False, "unknown plant";
    } except UnknownName {}
}
