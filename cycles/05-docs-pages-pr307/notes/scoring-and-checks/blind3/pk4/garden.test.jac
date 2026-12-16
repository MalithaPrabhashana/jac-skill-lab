test "a new garden has the built-in plants and at least ten pairs" {
    seed_garden();
    assert len(all_plants()) == len(BUILTIN_PLANTS);
    assert len(all_pairs()) >= 10;
    assert len(all_beds()) == 0;
    assert helps(find_plant("basil"), find_plant("tomato"));
    assert harms(find_plant("potato"), find_plant("tomato"));
    assert not helps(find_plant("tomato"), find_plant("basil"));
}

test "names are found loosely: case, plurals and spaces" {
    seed_garden();
    add_bed("Bed 2", 4);
    assert find_plant("Tomatoes").name == "tomato";
    assert find_plant("beans").name == "bean";
    assert find_bed("bed 2").name == "Bed 2";
    assert find_bed("bed2").name == "Bed 2";
}

test "a wrong name raises NoSuchName" {
    seed_garden();
    add_bed("bed 1", 4);
    try {
        find_bed("bed 9");
        assert False, "no error";
    } except NoSuchName as e {
        assert "bed 1" in str(e);
    }
    try {
        plant_in("kale", "bed 1", 1, "2026-05-01");
        assert False, "no error";
    } except NoSuchName {}
}

test "beds refuse a second of the same name and no room" {
    seed_garden();
    add_bed("bed 1", 4);
    for (name, room) in [("BED 1", 3), ("bed 3", 0), ("", 2)] {
        try {
            add_bed(name, room);
            assert False, f"added {name}";
        } except Refused {}
    }
    assert len(all_beds()) == 1;
}

test "planting fills a bed up to its room" {
    seed_garden();
    add_bed("bed 1", 4);
    p = plant_in("tomato", "bed 1", 3, "2026-05-01");
    assert p.count == 3 and plant_of(p).name == "tomato" and bed_of(p).name == "bed 1";
    assert p.watered == "2026-05-01";
    assert room_left(find_bed("bed 1")) == 1;
    try {
        plant_in("basil", "bed 1", 2, "2026-05-01");
        assert False, "no error";
    } except Refused as e {
        assert "room for 1" in str(e);
    }
    plant_in("basil", "bed 1", 1, "2026-05-01");
    assert room_left(find_bed("bed 1")) == 0;
}

test "planting next to a plant it harms is refused unless anyway" {
    seed_garden();
    add_bed("bed 1", 6);
    plant_in("onion", "bed 1", 1, "2026-05-01");
    try {
        plant_in("bean", "bed 1", 1, "2026-05-01");
        assert False, "no error";
    } except Refused as e {
        assert "onion" in str(e) and "harms" in str(e);
    }
    assert conflicts(find_plant("bean"), find_bed("bed 1")) == ["the onion in bed 1 harms bean"];
    assert conflicts(find_plant("carrot"), find_bed("bed 1")) == [];
    plant_in("bean", "bed 1", 1, "2026-05-01", True);
    assert len(plantings_in(find_bed("bed 1"))) == 2;
}

test "unplanting takes some or all, oldest first" {
    seed_garden();
    add_bed("bed 1", 10);
    plant_in("carrot", "bed 1", 3, "2026-04-01");
    plant_in("carrot", "bed 1", 2, "2026-05-01");
    assert unplant("carrot", "bed 1", 4) == 4;
    left = plantings_in(find_bed("bed 1"));
    assert len(left) == 1 and left[0].count == 1 and left[0].planted == "2026-05-01";
    assert unplant("carrots", "bed 1") == 1;
    assert plantings_in(find_bed("bed 1")) == [];
    try {
        unplant("carrot", "bed 1");
        assert False, "no error";
    } except NoSuchName {}
}

test "watering records the date for a bed or one plant in it" {
    seed_garden();
    add_bed("bed 1", 10);
    plant_in("carrot", "bed 1", 3, "2026-04-01");
    plant_in("onion", "bed 1", 2, "2026-04-01");
    assert water("bed 1", "onion", "2026-04-05") == 1;
    dates = {plant_of(p).name: p.watered for p in plantings_in(find_bed("bed 1"))};
    assert dates == {"carrot": "2026-04-01", "onion": "2026-04-05"};
    assert water("bed 1", "", "2026-04-06") == 2;
    try {
        water("bed 1", "", "someday");
        assert False, "no error";
    } except Refused {}
}

test "plants and pairs can be added, once" {
    seed_garden();
    k = add_plant("Kale", 3, 55);
    assert k.name == "kale" and k.water_every == 3;
    pr = add_pair("kale", "helps", "onion");
    assert pr.first == "kale" and pr.second == "onion";
    assert helps(find_plant("kale"), find_plant("onion"));
    for (a, kind, b) in [
        ("kale", "helps", "onion"),
        ("kale", "loves", "onion"),
        ("kale", "harms", "kale"),
    ] {
        try {
            add_pair(a, kind, b);
            assert False, f"added {a} {kind} {b}";
        } except Refused {}
    }
    try {
        add_plant("kale", 3, 55);
        assert False, "no error";
    } except Refused {}
}

test "removing a bed needs it empty" {
    seed_garden();
    add_bed("bed 1", 4);
    add_bed("bed 2", 4);
    plant_in("carrot", "bed 1", 1, "2026-04-01");
    try {
        remove_bed("bed 1");
        assert False, "no error";
    } except Refused {}
    assert remove_bed("bed 2") == "bed 2";
    assert [b.name for b in all_beds()] == ["bed 1"];
}

test "the garden is kept in its file and read back the same" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "kept.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    open_garden(path);
    assert len(all_plants()) == len(BUILTIN_PLANTS);
    add_bed("bed 1", 6);
    add_plant("kale", 3, 55);
    add_pair("kale", "harms", "carrot");
    plant_in("kale", "bed 1", 2, "2026-04-01");
    plant_in("onion", "bed 1", 1, "2026-04-02");
    water("bed 1", "kale", "2026-04-03");
    save_garden();
    pairs_before = [(p.first, p.kind, p.second) for p in all_pairs()];
    clear_garden();
    assert all_plants() == [];
    open_garden(path);
    assert [(p.first, p.kind, p.second) for p in all_pairs()] == pairs_before;
    rows = [
        (plant_of(p).name, p.count, p.planted, p.watered)
        for p in plantings_in(find_bed("bed 1"))
    ];
    assert rows == [
        ("kale", 2, "2026-04-01", "2026-04-03"),
        ("onion", 1, "2026-04-02", "2026-04-02"),
    ];
    assert find_plant("kale").harvest_after == 55;
}
