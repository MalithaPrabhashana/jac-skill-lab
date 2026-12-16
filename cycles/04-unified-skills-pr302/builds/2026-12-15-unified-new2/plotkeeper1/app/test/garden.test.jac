import os;
import from datetime { date }

test "a new garden starts with the built-in plants and at least ten pairs" {
    load_garden(os.path.join(os.environ["NEOJAC_TEST_DIR"], "never-written.json"));
    assert len(all_plants()) == len(BUILTIN_PLANTS);
    assert len(all_pairs()) >= 10;
    assert len(all_beds()) == 0;
    assert helps(find_plant("basil"), find_plant("tomato"));
    assert harms(find_plant("fennel"), find_plant("tomato"));
    assert not helps(find_plant("tomato"), find_plant("basil"));
}

test "beds have a name and a size, and names are unique" {
    seed_garden();
    add_bed("bed 1", 4);
    try {
        add_bed("Bed  1", 2);
        assert False, "a second bed 1 was added";
    } except WrongName {}
    try {
        add_bed("bed 2", 0);
        assert False, "a bed with no room was added";
    } except BadValue {}
    assert find_bed("BED 1").size == 4;
    assert find_bed("1").name == "bed 1";
    try {
        find_bed("bed 9");
        assert False, "found a bed that is not there";
    } except WrongName {}
}

test "plant names are found in any case and in the plural" {
    seed_garden();
    assert find_plant("Tomatoes").name == "tomato";
    assert find_plant("carrots").name == "carrot";
    assert find_plant("radishes").name == "radish";
    try {
        find_plant("triffid");
        assert False, "found a plant that is not there";
    } except WrongName {}
}

test "planting takes room, and same-day plantings of one plant merge" {
    seed_garden();
    add_bed("bed 1", 5);
    day = date(2026, 5, 1);
    plant_in("bed 1", "tomato", 2, day);
    plant_in("bed 1", "tomato", 1, day);
    plant_in("bed 1", "basil", 1, date(2026, 5, 2));
    bed = find_bed("bed 1");
    assert used(bed) == 4;
    assert len(plantings_in(bed)) == 2;
    assert plantings_in(bed)[0].count == 3;
    try {
        plant_in("bed 1", "carrot", 2, day);
        assert False, "planted past the bed's size";
    } except Refused {}
    assert used(bed) == 4;
}

test "planting next to a plant that harms it is refused unless forced" {
    seed_garden();
    add_bed("bed 1", 6);
    day = date(2026, 5, 1);
    plant_in("bed 1", "tomato", 1, day);
    assert conflicts(find_bed("bed 1"), find_plant("fennel")) == ["fennel harms tomato"];
    assert conflicts(find_bed("bed 1"), find_plant("potato")) == [
        "potato harms tomato",
        "tomato harms potato",
    ];
    try {
        plant_in("bed 1", "fennel", 1, day);
        assert False, "fennel was planted next to tomato";
    } except Refused as e {
        assert "fennel harms tomato" in str(e);
    }
    assert used(find_bed("bed 1")) == 1;
    plant_in("bed 1", "fennel", 1, day, True);
    assert used(find_bed("bed 1")) == 2;
}

test "unplant takes the newest first, or all" {
    seed_garden();
    add_bed("bed 1", 10);
    plant_in("bed 1", "lettuce", 2, date(2026, 4, 1));
    plant_in("bed 1", "lettuce", 3, date(2026, 4, 8));
    assert unplant("bed 1", "lettuce", 4) == 4;
    left = plantings_in(find_bed("bed 1"));
    assert len(left) == 1;
    assert left[0].count == 1 and left[0].planted == "2026-04-01";
    assert unplant("bed 1", "lettuce") == 1;
    assert len(plantings_in(find_bed("bed 1"))) == 0;
    try {
        unplant("bed 1", "lettuce");
        assert False, "took out lettuce that was not there";
    } except WrongName {}
}

test "watering is recorded for a bed or one plant in it" {
    seed_garden();
    add_bed("bed 1", 10);
    plant_in("bed 1", "lettuce", 2, date(2026, 4, 1));
    plant_in("bed 1", "radish", 2, date(2026, 4, 1));
    assert record_watering("bed 1", "radish", date(2026, 4, 3)) == 1;
    rows = plantings_in(find_bed("bed 1"));
    assert rows[0].watered == "2026-04-01" and rows[1].watered == "2026-04-03";
    assert record_watering("bed 1", "", date(2026, 4, 5)) == 2;
    assert all([p.watered == "2026-04-05" for p in plantings_in(find_bed("bed 1"))]);
    try {
        record_watering("bed 1", "tomato", date(2026, 4, 5));
        assert False, "watered tomato that is not there";
    } except WrongName {}
}

test "pairs can be added, and a contradiction is refused" {
    seed_garden();
    add_plant("kale", 3, 55);
    assert add_pair("kale", "helps", "onion") == "kale helps onion";
    assert add_pair("kale", "helps", "onion").endswith("(already known)");
    try {
        add_pair("kale", "harms", "onion");
        assert False, "kale both helps and harms onion";
    } except Refused {}
    try {
        add_pair("kale", "loves", "onion");
        assert False, "an unknown kind of pair was added";
    } except BadValue {}
    assert "kale helps onion" in pairs_of(find_plant("onion"));
}

test "a bed with plantings is removed only when forced" {
    seed_garden();
    add_bed("bed 1", 3);
    plant_in("bed 1", "pea", 2, date(2026, 3, 1));
    try {
        remove_bed("bed 1");
        assert False, "removed a planted bed";
    } except Refused {}
    assert remove_bed("bed 1", True) == 1;
    assert len(all_beds()) == 0;
}

test "the garden is kept in its file between runs" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "kept.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    load_garden(path);
    add_bed("bed 1", 4);
    add_plant("kale", 3, 55);
    add_pair("kale", "harms", "bean");
    plant_in("bed 1", "kale", 2, date(2026, 6, 1));
    record_watering("bed 1", "kale", date(2026, 6, 3));
    save_garden();
    reset_garden();
    assert len(all_beds()) == 0 and len(all_plants()) == 0;
    load_garden(path);
    bed = find_bed("bed 1");
    assert bed.size == 4;
    rows = plantings_in(bed);
    assert len(rows) == 1;
    assert plant_of(rows[0]).name == "kale";
    assert rows[0].count == 2
        and rows[0].planted == "2026-06-01"
        and rows[0].watered == "2026-06-03";
    assert harms(find_plant("kale"), find_plant("bean"));
    assert len(all_pairs()) == len(BUILTIN_PAIRS) + 1;
}

test "a file that is not a garden is refused" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "broken.json");
    with open(path, "w") as f {
        f.write("{not json");
    }
    try {
        load_garden(path);
        assert False, "loaded a broken file";
    } except Refused {}
}

test "dates are read as YYYY-MM-DD" {
    assert parse_day("2026-02-03") == date(2026, 2, 3);
    assert parse_day("") == date.today();
    try {
        parse_day("tomorrow");
        assert False, "read a date that is not one";
    } except BadValue {}
}
