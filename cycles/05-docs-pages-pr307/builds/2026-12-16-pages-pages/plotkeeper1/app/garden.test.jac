def fresh(tag: str) -> str {
    folder = os.path.join(os.environ["NEOJAC_TEST_DIR"], "garden-" + tag);
    if os.path.exists(folder) {
        for f in os.listdir(folder) {
            os.remove(os.path.join(folder, f));
        }
    } else {
        os.makedirs(folder);
    }
    open_garden(folder);
    return folder;
}

test "a new garden starts with the built-in plants and at least 10 pairs" {
    fresh("seed");
    assert len(all_plants()) >= 10;
    assert len(BUILT_IN_PAIRS) >= 10;
    assert helps(find_plant("basil"), find_plant("tomato"));
    assert harms(find_plant("potato"), find_plant("tomato"));
    assert clashes(find_plant("tomato"), find_plant("potato"));
    assert not helps(find_plant("tomato"), find_plant("basil"));
    assert all_beds() == [];
}

test "names are found whatever their case, spacing or plural" {
    fresh("names");
    add_bed("Bed 2", 4);
    assert find_bed("bed 2").name == "Bed 2";
    assert find_bed("  BED   2 ").name == "Bed 2";
    assert find_bed("2").name == "Bed 2";
    assert find_plant("Tomatoes").name == "tomato";
    assert find_plant("carrots").name == "carrot";
    try {
        find_bed("bed 9");
        assert False, "found a bed that is not there";
    } except UnknownName {}
    try {
        find_plant("triffid");
        assert False, "found a plant that is not there";
    } except UnknownName {}
}

test "beds and plants refuse duplicates and nonsense" {
    fresh("dupes");
    add_bed("north", 3);
    for (name, room) in [("north", 3), ("", 3), ("south", 0)] {
        try {
            add_bed(name, room);
            assert False, f"accepted bed {name!r} with room {room}";
        } except Refused {}
    }
    try {
        add_plant("tomato", 2, 70);
        assert False, "accepted a second tomato";
    } except Refused {}
    try {
        add_plant("kale", 0, 70);
        assert False, "accepted kale watered every 0 days";
    } except Refused {}
    kale = add_plant("Kale", 3, 55);
    assert kale.name == "kale";
}

test "the user can add pairs, once each" {
    fresh("pairs");
    add_plant("kale", 3, 55);
    add_pair("kale", "helps", "onion");
    add_pair("kale", "helps", "onion");
    add_pair("kale", "harms", "bean");
    assert helps(find_plant("kale"), find_plant("onion"));
    assert len([find_plant("kale") ->:Helps:-> [?:Plant]]) == 1;
    assert clashes(find_plant("bean"), find_plant("kale"));
    try {
        add_pair("kale", "loves", "onion");
        assert False, "accepted a pair that is neither helps nor harms";
    } except Refused {}
    try {
        add_pair("kale", "helps", "kale");
        assert False, "accepted a plant paired with itself";
    } except Refused {}
}

test "planting keeps to the bed's room" {
    fresh("room");
    add_bed("box", 4);
    p = sow("box", "tomato", 3, "2026-05-01", False);
    assert p.count == 3 and p.planted == "2026-05-01" and p.watered == "2026-05-01";
    assert used_room(find_bed("box")) == 3;
    try {
        sow("box", "basil", 2, "", False);
        assert False, "planted past the room";
    } except Refused {}
    try {
        sow("box", "basil", 0, "", False);
        assert False, "planted none";
    } except Refused {}
    sow("box", "basil", 1, "", False);
    assert used_room(find_bed("box")) == 4;
}

test "a plant next to one it harms is refused, and changes nothing, unless anyway" {
    fresh("harm");
    add_bed("box", 10);
    sow("box", "tomato", 2, "", False);
    try {
        sow("box", "potato", 1, "", False);
        assert False, "planted potato beside tomato";
    } except Harmful as e {
        assert "potato" in str(e) and "tomato" in str(e);
    }
    assert len(plantings_in(find_bed("box"))) == 1;
    assert clashes_in(find_bed("box"), find_plant("cabbage")) == ["tomato"];
    sow("box", "potato", 1, "", True);
    assert len(plantings_in(find_bed("box"))) == 2;
}

test "removing takes the newest planting first" {
    fresh("uproot");
    add_bed("box", 10);
    sow("box", "carrot", 2, "2026-04-01", False);
    sow("box", "carrot", 3, "2026-05-01", False);
    assert uproot("box", "carrot", 4) == 4;
    left = plantings_in(find_bed("box"));
    assert len(left) == 1 and left[0].count == 1 and left[0].planted == "2026-04-01";
    try {
        uproot("box", "carrot", 5);
        assert False, "took out more than there was";
    } except Refused {}
    assert uproot("box", "carrots", 0) == 1;
    assert plantings_in(find_bed("box")) == [];
    try {
        uproot("box", "carrot", 0);
        assert False, "took out carrot that is not there";
    } except UnknownName {}
}

test "watering and harvest dates follow the plant" {
    fresh("dates");
    add_bed("box", 10);
    set_today("2026-06-10");
    t = sow("box", "tomato", 1, "2026-06-01", False);
    b = sow("box", "basil", 1, "2026-06-01", False);
    assert water_due(t) == date(2026, 6, 3);
    assert harvest_due(t) == date(2026, 6, 1) + timedelta(days=75);
    assert water_bed("box", "basil") == 1;
    assert b.watered == "2026-06-10" and t.watered == "2026-06-01";
    assert water_bed("box", "") == 2;
    assert t.watered == "2026-06-10";
}

test "the garden is kept in its folder between runs" {
    folder = fresh("keep");
    add_bed("box", 5);
    add_plant("kale", 3, 55);
    add_pair("kale", "harms", "tomato");
    sow("box", "kale", 2, "2026-03-03", False);
    sow("box", "onion", 1, "2026-03-04", False);
    uproot("box", "onion", 0);
    save();
    assert os.path.exists(os.path.join(folder, FILE_NAME));
    open_garden(os.path.join(os.environ["NEOJAC_TEST_DIR"], "garden-elsewhere"));
    assert all_beds() == [];
    open_garden(folder);
    assert [b.name for b in all_beds()] == ["box"];
    kept = plantings_in(find_bed("box"));
    assert len(kept) == 1 and kept[0].count == 2 and kept[0].planted == "2026-03-03";
    assert plant_of(kept[0]).name == "kale" and find_plant("kale").harvest_days == 55;
    assert harms(find_plant("kale"), find_plant("tomato"));
    assert sow("box", "kale", 1, "", False).id > kept[0].id;
}
