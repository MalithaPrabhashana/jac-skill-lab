test "what needs water, by the days since it was last watered" {
    seed();
    add_bed("north", 20);
    put_in("north", "tomato", 1, "2026-05-01");
    put_in("north", "garlic", 1, "2026-05-01");
    put_in("north", "carrot", 1, "2026-05-02");
    assert [pl.num for pl in needs_water(date(2026, 5, 2))] == [];
    assert [pl.num for pl in needs_water(date(2026, 5, 3))] == [1];
    assert [pl.num for pl in needs_water(date(2026, 5, 6))] == [1, 2, 3];
    water(1, "2026-05-06");
    water(3, "2026-05-06");
    assert [pl.num for pl in needs_water(date(2026, 5, 6))] == [2];
}

test "what is ready to harvest, by the days since it was planted" {
    seed();
    add_bed("north", 20);
    put_in("north", "radish", 2, "2026-05-01");
    put_in("north", "tomato", 2, "2026-05-01");
    assert ready_to_harvest(date(2026, 5, 28)) == [];
    assert [plant_of(pl).name for pl in ready_to_harvest(date(2026, 5, 29))] == ["radish"];
    assert [plant_of(pl).name for pl in ready_to_harvest(date(2026, 7, 15))] == [
        "radish",
        "tomato",
    ];
}

test "what fits a bed sorts plants into good, fine and keep out" {
    seed();
    add_bed("north", 6);
    put_in("north", "basil", 1);
    put_in("north", "bean", 2);
    a = advise("north");
    assert a.bed == "north" and a.room == 3;
    good = {f.plant: f.friends for f in a.good};
    bad = {f.plant: f.foes for f in a.bad};
    fine = [f.plant for f in a.fine];
    assert good["tomato"] == ["basil"];
    assert good["corn"] == ["bean"];
    assert good["marigold"] == ["bean"];
    assert bad["fennel"] == ["bean"];
    assert bad["onion"] == ["bean"];
    assert "lettuce" in fine and "basil" in fine;
    assert len(a.good) + len(a.fine) + len(a.bad) == len(plants());
}

test "what fits an unknown bed is a wrong name" {
    try {
        advise("nowhere");
        assert False, "no error";
    } except UnknownName {}
}

test "removing a plant reaches every planting it helps, and on, each once" {
    seed();
    add_bed("A", 30);
    add_bed("B", 30);
    put_in("A", "marigold", 1);
    put_in("A", "bean", 1);
    put_in("A", "corn", 1);
    put_in("A", "squash", 1);
    put_in("A", "tomato", 1);
    put_in("A", "lettuce", 1);
    put_in("B", "corn", 1);
    w = affected_by("marigold");
    assert sorted([pl.num for pl in w.found]) == [2, 3, 4, 5];
    assert len(w.found) == len(set([pl.num for pl in w.found]));
    assert w.via[3] == "bean #2";
    assert w.via[2] == "marigold #1";
}

test "the walk follows helps however far it goes" {
    seed();
    add_plant("p1", 2, 30);
    add_plant("p2", 2, 30);
    add_plant("p3", 2, 30);
    add_plant("p4", 2, 30);
    add_pair("p1", "helps", "p2");
    add_pair("p2", "helps", "p3");
    add_pair("p3", "helps", "p4");
    add_pair("p4", "helps", "p1");
    add_bed("long", 10);
    for name in ["p1", "p2", "p3", "p4"] {
        put_in("long", name, 1);
    }
    w = affected_by("p1");
    assert [pl.num for pl in w.found] == [2, 3, 4];
    assert w.via[4] == "p3 #3";
}

test "a bed or a planting number narrows where the walk starts" {
    seed();
    add_bed("A", 30);
    add_bed("B", 30);
    put_in("A", "bean", 1);
    put_in("A", "corn", 1);
    put_in("B", "bean", 1);
    put_in("B", "squash", 1);
    assert sorted([pl.num for pl in affected_by("bean").found]) == [2, 4];
    assert [pl.num for pl in affected_by("bean", "B").found] == [4];
    assert [pl.num for pl in affected_by("#2").found] == [1];
    assert [pl.num for pl in affected_by("3").found] == [4];
}

test "a plant that helps nothing beside it affects nothing" {
    seed();
    add_bed("A", 10);
    put_in("A", "lettuce", 1);
    put_in("A", "tomato", 1);
    assert affected_by("lettuce").found == [];
    assert affected_by("tomato").found == [];
}
