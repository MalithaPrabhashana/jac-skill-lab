import from datetime { date }

test "what needs water is what has gone its days without water" {
    seed_garden();
    add_bed("bed 1", 10);
    plant_in("bed 1", "cucumber", 1, date(2026, 7, 1));
    plant_in("bed 1", "onion", 2, date(2026, 7, 1));
    plant_in("bed 1", "lettuce", 2, date(2026, 7, 9));
    due = needs_water(date(2026, 7, 4));
    assert [(w.plant, w.late) for w in due] == [("cucumber", 2)];
    due = needs_water(date(2026, 7, 5));
    assert [(w.plant, w.late) for w in due] == [("cucumber", 3), ("onion", 0)];
    record_watering("bed 1", "cucumber", date(2026, 7, 5));
    assert [w.plant for w in needs_water(date(2026, 7, 5))] == ["onion"];
    assert all([w.plant != "lettuce" for w in needs_water(date(2026, 7, 6))]);
}

test "what is ready to harvest is what has had its days to harvest" {
    seed_garden();
    add_bed("bed 1", 10);
    plant_in("bed 1", "radish", 3, date(2026, 3, 1));
    plant_in("bed 1", "lettuce", 2, date(2026, 3, 1));
    assert ready_to_harvest(date(2026, 3, 25)) == [];
    ripe = ready_to_harvest(date(2026, 3, 26));
    assert len(ripe) == 1;
    assert ripe[0].plant == "radish" and ripe[0].count == 3 and ripe[0].ready == "2026-03-26";
    assert [r.plant for r in ready_to_harvest(date(2026, 4, 30))] == ["radish", "lettuce"];
}

test "what fits a bed leaves out what harms or is harmed, and puts companions first" {
    seed_garden();
    add_bed("bed 1", 4);
    plant_in("bed 1", "tomato", 2, date(2026, 5, 1));
    names = [f.plant for f in fits("bed 1")];
    assert "fennel" not in names and "potato" not in names;
    assert names[0] == "basil" or names[0] == "carrot" or names[0] == "marigold";
    friends = {f.plant: f.friends for f in fits("bed 1")};
    assert friends["basil"] == ["tomato"];
    assert friends["carrot"] == ["tomato"];
    assert friends["lettuce"] == [];
    assert all([f.room == 2 for f in fits("bed 1")]);
}

test "a full bed fits nothing" {
    seed_garden();
    add_bed("bed 1", 2);
    plant_in("bed 1", "tomato", 2, date(2026, 5, 1));
    assert room_in("bed 1") == 0;
    assert fits("bed 1") == [];
}

test "removing a plant affects what it helps, and what those help, each once" {
    seed_garden();
    add_bed("bed 1", 20);
    add_bed("bed 2", 20);
    day = date(2026, 5, 1);
    for name in ["basil", "tomato", "carrot", "onion", "lettuce"] {
        plant_in("bed 1", name, 2, day);
    }
    plant_in("bed 1", "carrot", 1, date(2026, 5, 2));
    plant_in("bed 2", "tomato", 1, day);
    plant_in("bed 2", "carrot", 1, day);
    hit = affected("basil");
    seen = [(a.bed, a.plant, a.count, a.via) for a in hit];
    assert seen[0] == ("bed 1", "tomato", 2, "basil");
    assert ("bed 1", "carrot", 2, "tomato") in seen;
    assert ("bed 1", "carrot", 1, "tomato") in seen;
    assert ("bed 1", "onion", 2, "carrot") in seen;
    assert len(seen) == 4;
    assert all([a.bed == "bed 1" for a in hit]);
    assert all([a.plant != "lettuce" for a in hit]);
}

test "affected can be limited to one bed, and counts no plant twice in a loop" {
    seed_garden();
    add_bed("bed 1", 20);
    add_bed("bed 2", 20);
    day = date(2026, 5, 1);
    plant_in("bed 1", "corn", 1, day);
    plant_in("bed 1", "bean", 1, day);
    plant_in("bed 1", "squash", 1, day);
    plant_in("bed 2", "squash", 1, day);
    plant_in("bed 2", "corn", 1, day);
    plant_in("bed 2", "bean", 1, day);
    hit = affected("squash", "bed 2");
    assert [(a.bed, a.plant, a.via) for a in hit] == [
        ("bed 2", "corn", "squash"),
        ("bed 2", "bean", "corn"),
    ];
    assert len(affected("squash")) == 4;
    assert affected("pea") == [];
    try {
        affected("pea", "bed 1");
        assert False, "removed pea from a bed it is not in";
    } except WrongName {}
}
