test "the built-in garden knows plants and at least ten pairs" {
    seed();
    assert len(plants()) >= 10;
    pairs = 0;
    for k in plants() {
        pairs += len([k ->:Helps:->]) + len([k ->:Harms:->]);
    }
    assert pairs >= 10;
    assert helps(find_plant("basil"), find_plant("tomato"));
    assert harms(find_plant("onion"), find_plant("bean"));
    assert len(beds()) == 0;
}

test "names are found whatever their case, spacing or plural" {
    seed();
    add_bed("Bed  2", 4);
    assert find_bed("bed 2").name == "bed 2";
    assert find_bed(" BED 2 ").capacity == 4;
    assert find_plant("Tomatoes").name == "tomato";
    assert find_plant("carrots").name == "carrot";
}

test "a wrong name raises NotFound" {
    seed();
    add_bed("north", 4);
    try {
        find_bed("south");
        assert False, "found a bed that is not there";
    } except NotFound {}
    try {
        plant_in("triffid", "north", 1);
        assert False, "planted a plant that is not known";
    } except NotFound {}
}

test "a bed is refused twice, and a bed needs room" {
    seed();
    add_bed("north", 4);
    for (name, room) in [("North", 3), ("east", 0)] {
        try {
            add_bed(name, room);
            assert False, f"added {name}";
        } except Refused {}
    }
    assert len(beds()) == 1;
}

test "planting counts toward the bed's room" {
    seed();
    add_bed("north", 4);
    plant_in("tomato", "north", 3, "2026-05-01");
    assert used(find_bed("north")) == 3;
    try {
        plant_in("basil", "north", 2);
        assert False, "planted past the bed's room";
    } except Refused {}
    plant_in("basil", "north", 1);
    assert used(find_bed("north")) == 4;
}

test "the same plant on the same day joins its planting" {
    seed();
    add_bed("north", 9);
    plant_in("tomato", "north", 2, "2026-05-01");
    p = plant_in("tomato", "north", 1, "2026-05-01");
    assert p.count == 3;
    assert len(plantings()) == 1;
    plant_in("tomato", "north", 1, "2026-05-02");
    assert len(plantings()) == 2;
}

test "a plant is not put beside one it harms or is harmed by unless asked" {
    seed();
    add_bed("north", 9);
    plant_in("tomato", "north", 1);
    try {
        plant_in("potato", "north", 1);
        assert False, "planted potato beside tomato";
    } except Refused as e {
        assert "potato harms tomato" in str(e);
    }
    plant_in("onion", "north", 1);
    try {
        plant_in("bean", "north", 1);
        assert False, "planted bean beside onion";
    } except Refused as e {
        assert "onion harms bean" in str(e);
    }
    plant_in("bean", "north", 1, "", True);
    assert len(clashes(find_plant("pea"), find_bed("north"))) == 1;
}

test "unplant takes the oldest first, or everything" {
    seed();
    add_bed("north", 9);
    plant_in("tomato", "north", 2, "2026-05-01");
    plant_in("tomato", "north", 3, "2026-05-08");
    assert unplant("tomatoes", "north", 3) == 3;
    left = plantings();
    assert len(left) == 1 and left[0].count == 2 and left[0].planted == "2026-05-08";
    assert unplant("tomato", "north") == 2;
    assert plantings() == [];
    try {
        unplant("tomato", "north");
        assert False, "took out what was not there";
    } except NotFound {}
}

test "watering is recorded for a bed, a plant, or everything" {
    seed();
    add_bed("north", 9);
    add_bed("south", 9);
    plant_in("tomato", "north", 1, "2026-05-01");
    plant_in("basil", "north", 1, "2026-05-01");
    plant_in("carrot", "south", 1, "2026-05-01");
    assert record_watering("north", "basil", "2026-05-03") == 1;
    assert record_watering("south", "", "2026-05-04") == 1;
    assert record_watering("", "", "2026-05-05") == 3;
    assert all([p.watered == "2026-05-05" for p in plantings()]);
    try {
        record_watering("south", "basil");
        assert False, "watered basil where there is none";
    } except NotFound {}
}

test "a pair is added once, and only as helps or harms" {
    seed();
    add_plant("kale", 3, 55);
    assert add_pair("kale", "helps", "bean") == "kale helps bean";
    assert add_pair("kale", "helps", "bean") == "kale already helps bean";
    assert helps(find_plant("kale"), find_plant("bean"));
    try {
        add_pair("kale", "likes", "bean");
        assert False, "accepted 'likes'";
    } except Refused {}
}

test "removing a bed removes its plantings" {
    seed();
    add_bed("north", 9);
    plant_in("tomato", "north", 2);
    plant_in("basil", "north", 1);
    assert remove_bed("north") == 2;
    assert beds() == [] and plantings() == [];
}

test "the garden is saved and read back whole" {
    folder = os.path.join(os.environ["NEOJAC_TEST_DIR"], "roundtrip");
    os.makedirs(folder, exist_ok=True);
    path = os.path.join(folder, DATA_FILE);
    if os.path.exists(path) {
        os.remove(path);
    }
    open_garden(path);
    add_plant("kale", 3, 55);
    add_pair("kale", "harms", "bean");
    add_bed("north", 6);
    plant_in("tomato", "north", 2, "2026-05-01");
    record_watering("north", "", "2026-05-02");
    save_garden();
    clear();
    assert plants() == [];
    open_garden(path);
    assert find_plant("kale").water_every == 3;
    assert harms(find_plant("kale"), find_plant("bean"));
    assert helps(find_plant("basil"), find_plant("tomato"));
    p = plantings_in(find_bed("north"))[0];
    assert plant_of(p).name == "tomato" and p.count == 2;
    assert p.planted == "2026-05-01" and p.watered == "2026-05-02";
}

test "a date is read as YYYY-MM-DD and today can be fixed" {
    assert day_or_today("2026-05-01") == "2026-05-01";
    try {
        parse_day("May 1st");
        assert False, "read a date that is not one";
    } except Refused {}
    os.environ["PLOTKEEPER_TODAY"] = "2026-07-04";
    assert today_iso() == "2026-07-04";
    assert day_or_today("") == "2026-07-04";
}
