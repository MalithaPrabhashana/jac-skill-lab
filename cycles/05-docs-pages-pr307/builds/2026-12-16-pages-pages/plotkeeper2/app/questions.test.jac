test "water is due once its days have passed since the last watering" {
    seed();
    add_bed("north", 9);
    plant_in("basil", "north", 1, "2026-05-01");
    plant_in("onion", "north", 1, "2026-05-01");
    assert needs_water("2026-05-02") == [];
    due = needs_water("2026-05-03");
    assert [w.plant for w in due] == ["basil"];
    assert due[0].overdue == 0;
    due = needs_water("2026-05-06");
    assert [w.plant for w in due] == ["basil", "onion"];
    assert due[0].overdue == 3 and due[1].overdue == 1;
    record_watering("north", "basil", "2026-05-06");
    assert [w.plant for w in needs_water("2026-05-06")] == ["onion"];
    assert "Nothing needs water" in show_water("2026-05-02");
}

test "a planting is ready once its days to harvest have passed" {
    seed();
    add_bed("north", 9);
    plant_in("radish", "north", 2, "2026-05-01");
    plant_in("tomato", "north", 1, "2026-05-01");
    assert ready_to_harvest("2026-05-25") == [];
    ready = ready_to_harvest("2026-05-26");
    assert len(ready) == 1 and ready[0].plant == "radish" and ready[0].ready_on == "2026-05-26";
    assert len(ready_to_harvest("2026-07-15")) == 2;
    assert "2 radishes" in show_harvest("2026-06-01");
}

test "what fits a bed puts companions first and keeps harmful plants out" {
    seed();
    add_bed("north", 4);
    plant_in("tomato", "north", 2);
    fit = what_fits("north");
    assert fit.room == 2;
    verdicts = {c.plant: c.verdict for c in fit.choices};
    assert verdicts["basil"] == "good";
    assert verdicts["carrot"] == "good";
    assert verdicts["potato"] == "bad";
    assert verdicts["cabbage"] == "bad";
    assert verdicts["lettuce"] == "fine";
    text = show_fits("north");
    assert text.index("basil") < text.index("Keep out");
    plant_in("basil", "north", 2);
    assert "is full" in show_fits("north");
}

test "removing a plant affects what it helps, and what those help, each once" {
    seed();
    add_bed("north", 20);
    add_bed("south", 20);
    plant_in("basil", "north", 1);
    plant_in("tomato", "north", 2);
    plant_in("carrot", "north", 3);
    plant_in("onion", "north", 4);
    plant_in("lettuce", "north", 1);
    plant_in("carrot", "south", 5);
    found = affected_by_removing("basil");
    assert [(a.plant, a.helped_by) for a in found] == [
        ("tomato", "basil"),
        ("carrot", "tomato"),
        ("onion", "carrot"),
    ];
    assert all([a.bed == "north" for a in found]);
    onion = affected_by_removing("onion");
    assert [(a.bed, a.plant) for a in onion] == [("north", "carrot")];
    assert affected_by_removing("lettuce") == [];
}

test "the chain follows a long line of helpers, and one bed when asked" {
    seed();
    add_plant("a", 1, 1);
    add_plant("b", 1, 1);
    add_plant("c", 1, 1);
    add_plant("d", 1, 1);
    add_pair("a", "helps", "b");
    add_pair("b", "helps", "c");
    add_pair("c", "helps", "d");
    add_pair("d", "helps", "a");
    add_pair("d", "helps", "b");
    add_bed("one", 20);
    add_bed("two", 20);
    for name in ["a", "b", "c", "d"] {
        plant_in(name, "one", 1);
    }
    plant_in("a", "two", 1);
    plant_in("b", "two", 1);
    names = [a.plant for a in affected_by_removing("a", "one")];
    assert names == ["b", "c", "d"];
    both = affected_by_removing("a");
    assert sorted([(x.bed, x.plant) for x in both]) == [
        ("one", "b"),
        ("one", "c"),
        ("one", "d"),
        ("two", "b"),
    ];
    assert "two: 1 b (helped by a)" in show_affected("a");
}

test "asking about a plant that is not planted is a wrong name" {
    seed();
    add_bed("north", 4);
    try {
        affected_by_removing("pea");
        assert False, "found pea";
    } except NotFound {}
}
