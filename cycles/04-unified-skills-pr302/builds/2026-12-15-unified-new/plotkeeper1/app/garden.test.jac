import os;

def fresh(name: str) -> str {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], name + ".json");
    if os.path.exists(path) {
        os.remove(path);
    }
    load_garden(path);
    return path;
}

test "a new garden knows plants and at least ten pairs" {
    fresh("t1");
    assert len(beds()) == 0;
    assert len(plants()) >= 10;
    assert len(pairs()) >= 10;
    assert helps(find_plant("basil"), find_plant("tomato"));
    assert harms(find_plant("fennel"), find_plant("tomato"));
}

test "beds are added and found by loose names" {
    fresh("t2");
    add_bed("Bed 2", 4);
    assert find_bed("bed 2").name == "Bed 2";
    assert find_bed("2").name == "Bed 2";
    assert find_bed("BED 2").room == 4;
    try {
        find_bed("bed 9");
        assert False, "bed 9 was found";
    } except UnknownName {}
    try {
        add_bed("bed 2", 3);
        assert False, "a second bed 2 was added";
    } except BadRequest {}
}

test "plurals find their plant" {
    fresh("t3");
    assert find_plant("tomatoes").name == "tomato";
    assert find_plant("Carrots").name == "carrot";
    assert find_plant("strawberries").name == "strawberry";
    try {
        find_plant("triffid");
        assert False, "a triffid was found";
    } except UnknownName {}
}

test "planting uses room and refuses past it" {
    fresh("t4");
    add_bed("A", 4);
    plant_in("tomato", "A", 3, on="2026-12-01");
    assert used_room(find_bed("A")) == 3;
    try {
        plant_in("basil", "A", 2);
        assert False, "planted past the bed's room";
    } except BadRequest {}
    plant_in("basil", "A", 1);
    assert used_room(find_bed("A")) == 4;
}

test "planting next to a harmful plant needs force" {
    fresh("t5");
    add_bed("A", 10);
    plant_in("tomato", "A", 2);
    try {
        plant_in("potato", "A", 1);
        assert False, "potato planted beside tomato without force";
    } except Conflict as e {
        assert "potato harms the tomato" in str(e);
    }
    assert len(plantings()) == 1;
    plant_in("fennel", "A", 1, force=True);
    assert len(plantings()) == 2;
}

test "harm is seen in both directions" {
    fresh("t6");
    add_bed("A", 10);
    plant_in("fennel", "A", 1);
    problems = harm_with(find_plant("tomato"), find_bed("A"));
    assert problems == ["the fennel in A harms tomato"], f"{problems}";
}

test "the garden is kept between runs" {
    path = fresh("t7");
    add_bed("A", 5);
    add_plant("kale", 3, 55);
    add_pair("kale", "helps", "onion");
    plant_in("kale", "A", 2, on="2026-11-01");
    save_garden();
    clear_garden();
    assert len(beds()) == 0;
    load_garden(path);
    assert find_bed("A").room == 5;
    assert find_plant("kale").harvest_after == 55;
    assert helps(find_plant("kale"), find_plant("onion"));
    only = plantings()[0];
    assert only.count == 2 and only.planted == "2026-11-01";
    assert plant_of(only).name == "kale" and bed_of(only).name == "A";
    later = plant_in("onion", "A", 1);
    assert later.id == only.id + 1;
}

test "unplant takes some or all" {
    fresh("t8");
    add_bed("A", 10);
    plant_in("carrot", "A", 3);
    plant_in("carrot", "A", 2);
    assert unplant("carrot", "A", 4) == 4;
    assert used_room(find_bed("A")) == 1;
    assert unplant("carrots", "A") == 1;
    assert len(plantings()) == 0;
    try {
        unplant("carrot", "A");
        assert False, "took out carrots that were not there";
    } except UnknownName {}
}

test "watering a bed or one plant in it" {
    fresh("t9");
    add_bed("A", 10);
    plant_in("carrot", "A", 1, on="2026-12-01");
    plant_in("onion", "A", 1, on="2026-12-01");
    done = record_watering("A", "onion", on="2026-12-05");
    assert len(done) == 1;
    assert [p.watered for p in plantings()] == ["2026-12-01", "2026-12-05"];
    record_watering("A", on="2026-12-06");
    assert [p.watered for p in plantings()] == ["2026-12-06", "2026-12-06"];
}

test "removing a bed removes its plantings" {
    fresh("t10");
    add_bed("A", 10);
    add_bed("B", 10);
    plant_in("carrot", "A", 1);
    plant_in("onion", "B", 1);
    assert remove_bed("A") == 1;
    assert [b.name for b in beds()] == ["B"];
    assert len(plantings()) == 1;
}

test "bad values are refused" {
    fresh("t11");
    for attempt in [
        lambda { add_bed("A", 0); },
        lambda { add_plant("kale", 0, 10); },
        lambda { add_pair("basil", "likes", "tomato"); },
        lambda { parse_day("tomorrow"); },
    ] {
        try {
            attempt();
            assert False, "a bad value was taken";
        } except BadRequest {}
    }
}
