test "the built-in garden knows plants and at least ten pairs" {
    seed_garden();
    assert len(plants()) >= 10;
    pairs = describe_pairs().split("\n");
    assert len(pairs) >= 10;
    assert "basil helps tomato" in pairs;
    assert "fennel harms tomato" in pairs;
    assert beds() == [];
}

test "beds are found by their name or number, in any case" {
    seed_garden();
    add_bed("Bed 2", 4);
    assert find_bed("bed 2").name == "Bed 2";
    assert find_bed("2").name == "Bed 2";
    assert find_bed("  BED   2 ").room == 4;
    try {
        find_bed("bed 3");
        assert False, "found a bed that is not there";
    } except NotFound {}
}

test "a bed's name is taken once, and needs room" {
    seed_garden();
    add_bed("herbs", 3);
    try {
        add_bed("Herbs", 5);
        assert False, "a second herbs bed";
    } except Refused {}
    try {
        add_bed("tiny", 0);
        assert False, "a bed with no room";
    } except Refused {}
    assert len(beds()) == 1;
}

test "plants are found by plural names, and unknown plants are wrong names" {
    seed_garden();
    assert find_plant("Tomatoes").name == "tomato";
    assert find_plant("beans").name == "bean";
    assert find_plant("strawberries").name == "strawberry";
    try {
        find_plant("kale");
        assert False, "kale is not built in";
    } except NotFound {}
    add_plant("Kale", 3, 55);
    assert find_plant("kale").water_every == 3;
}

test "planting fills a bed up to its room and no further" {
    seed_garden();
    add_bed("1", 4);
    plant("tomato", "1", 3, date(2026, 5, 1));
    assert used(find_bed("1")) == 3;
    try {
        plant("basil", "1", 2, date(2026, 5, 1));
        assert False, "over the room";
    } except Refused as e {
        assert "room for 1" in str(e);
    }
    plant("basil", "1", 1, date(2026, 5, 1));
    assert room_left(find_bed("1")) == 0;
}

test "planting next to a plant it harms needs force" {
    seed_garden();
    add_bed("1", 10);
    plant("tomato", "1", 2, date(2026, 5, 1));
    try {
        plant("fennel", "1", 1, date(2026, 5, 1));
        assert False, "fennel went in next to tomato";
    } except HarmWarning as w {
        assert w.harmed == ["tomato"];
        assert w.plant == "fennel";
    }
    try {
        plant("potato", "1", 1, date(2026, 5, 1));
        assert False, "potato went in next to tomato";
    } except HarmWarning {}
    assert len(plantings_in(find_bed("1"))) == 1;
    plant("fennel", "1", 1, date(2026, 5, 1), force=True);
    assert len(plantings_in(find_bed("1"))) == 2;
}

test "the same plant on the same day is one planting" {
    seed_garden();
    add_bed("1", 10);
    plant("bean", "1", 2, date(2026, 5, 1));
    plant("bean", "1", 3, date(2026, 5, 1));
    plant("bean", "1", 1, date(2026, 5, 2));
    counts = [p.count for p in plantings_in(find_bed("1"))];
    assert sorted(counts) == [1, 5];
}

test "unplanting takes the oldest first, and all when no count is given" {
    seed_garden();
    add_bed("1", 10);
    plant("bean", "1", 2, date(2026, 5, 3));
    plant("bean", "1", 3, date(2026, 5, 1));
    assert unplant("bean", "1", 4) == 4;
    left = plantings_in(find_bed("1"));
    assert len(left) == 1 and left[0].count == 1 and left[0].planted == date(2026, 5, 3);
    assert unplant("beans", "1") == 1;
    assert plantings_in(find_bed("1")) == [];
    try {
        unplant("bean", "1");
        assert False, "took out what was not there";
    } except NotFound {}
}

test "watering marks a bed or one plant in it" {
    seed_garden();
    add_bed("1", 10);
    plant("tomato", "1", 2, date(2026, 5, 1));
    plant("basil", "1", 1, date(2026, 5, 1));
    assert water("1", "basil", date(2026, 5, 4)) == 1;
    marks = {plant_of(p).name: p.watered for p in plantings_in(find_bed("1"))};
    assert marks["basil"] == date(2026, 5, 4) and marks["tomato"] is None;
    assert water("1", "", date(2026, 5, 5)) == 2;
    try {
        water("1", "corn", date(2026, 5, 5));
        assert False, "watered corn that is not there";
    } except NotFound {}
}

test "a pair replaces what was known of the two plants" {
    seed_garden();
    assert add_pair("tomato", "basil", True) == "tomato helps basil";
    assert helps(find_plant("tomato"), find_plant("basil"));
    add_pair("tomato", "basil", False);
    assert harms(find_plant("tomato"), find_plant("basil"));
    assert not helps(find_plant("tomato"), find_plant("basil"));
    try {
        add_pair("tomato", "tomato", True);
        assert False, "a plant paired with itself";
    } except Refused {}
}

test "removing a bed removes its plantings" {
    seed_garden();
    add_bed("1", 5);
    add_bed("2", 5);
    plant("corn", "1", 2, date(2026, 5, 1));
    assert remove_bed("bed 1") == 1;
    assert [b.name for b in beds()] == ["2"];
}

test "a garden is kept in its file and read back the same" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "garden.json");
    seed_garden();
    add_plant("kale", 3, 55);
    add_pair("kale", "cabbage", True);
    add_bed("bed 2", 6);
    plant("tomato", "2", 3, date(2026, 5, 1));
    water("2", "", date(2026, 5, 7));
    before = garden_to_json();
    save_garden(path);
    new_garden();
    assert beds() == [];
    load_garden(path);
    assert garden_to_json() == before;
    assert helps(find_plant("kale"), find_plant("cabbage"));
    p = plantings_in(find_bed("2"))[0];
    assert p.count == 3 and p.planted == date(2026, 5, 1) and p.watered == date(2026, 5, 7);
}

test "a folder with no garden file starts with the built-in garden" {
    load_garden(os.path.join(os.environ["NEOJAC_TEST_DIR"], "missing.json"));
    assert len(plants()) >= 10 and beds() == [];
}
