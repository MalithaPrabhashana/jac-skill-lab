import os;
import tempfile;

test "a new garden starts with the built-in plants and at least 10 pairs" {
    seed();
    assert len(all_plants()) >= 20;
    pairs = 0;
    for p in all_plants() {
        pairs += len([p ->:Helps:->]) + len([p ->:Harms:->]);
    }
    assert pairs >= 10, f"{pairs} pairs";
    assert helps(find_plant("basil"), find_plant("tomato"));
    assert harms(find_plant("fennel"), find_plant("tomato"));
}

test "beds are found by name, with or without 'bed'" {
    seed();
    add_bed("Bed 2", 8);
    assert find_bed("bed 2").capacity == 8;
    assert find_bed("2").name == "bed 2";
    assert find_bed("  BED   2 ").name == "bed 2";
}

test "plants are found by singular or plural name" {
    seed();
    assert find_plant("Tomatoes").name == "tomato";
    assert find_plant("carrots").name == "carrot";
    assert find_plant("radishes").name == "radish";
}

test "an unknown or taken name is an UnknownName" {
    seed();
    add_bed("bed 1", 4);
    for attempt in [
        lambda { find_bed("bed 9"); },
        lambda { find_plant("zucchini"); },
        lambda { add_bed("bed 1", 3); },
        lambda { add_plant("tomato", 1, 1); },
        lambda { check_day("2026-13-40"); },
    ] {
        try {
            attempt();
            assert False, "no error";
        } except UnknownName {}
    }
}

test "planting fills a bed up to its room and no further" {
    seed();
    add_bed("bed 1", 4);
    sow("tomato", "bed 1", 3, "2026-05-01");
    assert room_left(find_bed("bed 1")) == 1;
    try {
        sow("basil", "bed 1", 2, "2026-05-01");
        assert False, "planted past the room";
    } except Refused as e {
        assert "room for 1" in str(e);
    }
    assert used(find_bed("bed 1")) == 3;
}

test "planting the same plant on the same day adds to the planting" {
    seed();
    add_bed("bed 1", 10);
    sow("tomato", "bed 1", 2, "2026-05-01");
    sow("tomatoes", "bed 1", 1, "2026-05-01");
    sow("tomato", "bed 1", 1, "2026-05-03");
    counts = sorted([p.count for p in plantings_in(find_bed("bed 1"))]);
    assert counts == [1, 3];
}

test "planting next to a plant it harms is refused until confirmed" {
    seed();
    add_bed("bed 1", 10);
    sow("tomato", "bed 1", 2, "2026-05-01");
    try {
        sow("fennel", "bed 1", 1, "2026-05-01");
        assert False, "no clash";
    } except Clash as e {
        assert "fennel harms tomato" in str(e);
    }
    assert len(plantings_in(find_bed("bed 1"))) == 1;
    assert clashes(find_plant("potato"), find_bed("bed 1")) == ["potato harms tomato"];
    sow("fennel", "bed 1", 1, "2026-05-01", True);
    assert len(plantings_in(find_bed("bed 1"))) == 2;
}

test "a clash is found whichever plant does the harm" {
    seed();
    add_bed("bed 1", 10);
    sow("fennel", "bed 1", 1, "2026-05-01");
    assert clashes(find_plant("tomato"), find_bed("bed 1")) == ["fennel harms tomato"];
}

test "unplanting takes some or all, oldest first" {
    seed();
    add_bed("bed 1", 10);
    sow("carrot", "bed 1", 2, "2026-05-01");
    sow("carrot", "bed 1", 3, "2026-05-08");
    assert unplant("carrot", "bed 1", 3) == 3;
    left = plantings_in(find_bed("bed 1"));
    assert [(p.count, p.planted) for p in left] == [(2, "2026-05-08")];
    assert unplant("carrots", "bed 1") == 2;
    assert len(plantings_in(find_bed("bed 1"))) == 0;
    try {
        unplant("carrot", "bed 1");
        assert False, "nothing to unplant";
    } except UnknownName {}
}

test "watering records the date for a bed or one plant in it" {
    seed();
    add_bed("bed 1", 10);
    sow("carrot", "bed 1", 2, "2026-05-01");
    sow("lettuce", "bed 1", 2, "2026-05-01");
    assert water("bed 1", "lettuce", "2026-05-04") == 1;
    got = {plant_of(p).name: p.watered for p in plantings_in(find_bed("bed 1"))};
    assert got == {"carrot": "2026-05-01", "lettuce": "2026-05-04"};
    assert water("bed 1", "", "2026-05-05") == 2;
}

test "a bed with plantings is not removed" {
    seed();
    add_bed("bed 1", 10);
    sow("carrot", "bed 1", 2, "2026-05-01");
    try {
        remove_bed("bed 1");
        assert False, "removed";
    } except Refused {}
    unplant("carrot", "bed 1");
    assert remove_bed("1") == "bed 1";
    assert len(all_beds()) == 0;
}

test "pairs the user adds are kept, and contradictions refused" {
    seed();
    add_plant("zucchini", 2, 50);
    assert add_pair("helps", "zucchini", "basil") == "zucchini helps basil";
    assert helps(find_plant("zucchini"), find_plant("basil"));
    try {
        add_pair("harms", "zucchini", "basil");
        assert False, "contradiction kept";
    } except Refused {}
    try {
        add_pair("loves", "zucchini", "basil");
        assert False, "unknown kind";
    } except UnknownName {}
}

test "the garden is kept in its file and read back the same" {
    path = os.path.join(tempfile.mkdtemp(dir=os.environ["NEOJAC_TEST_DIR"]), "plotkeeper.json");
    load(path);
    assert len(all_plants()) >= 20;
    add_bed("bed 1", 5);
    add_plant("zucchini", 2, 50);
    add_pair("harms", "zucchini", "carrot");
    sow("tomato", "bed 1", 2, "2026-05-01");
    water("bed 1", "", "2026-05-03");
    save(path);
    clear();
    assert len(all_beds()) == 0 and len(all_plants()) == 0;
    load(path);
    b = find_bed("bed 1");
    p = plantings_in(b)[0];
    assert (b.capacity, plant_of(p).name, p.count, p.planted, p.watered)
        == (5, "tomato", 2, "2026-05-01", "2026-05-03");
    assert harms(find_plant("zucchini"), find_plant("carrot"));
    assert find_plant("zucchini").harvest_days == 50;
}
