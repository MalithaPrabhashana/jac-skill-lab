test "the built-in list has plants and at least ten pairs" {
    seed();
    assert len(plants()) >= 10;
    assert len(pairs()) >= 10;
    assert ("basil", "helps", "tomato") in pairs();
    assert ("fennel", "harms", "tomato") in pairs();
}

test "beds are found by name, case and a bed prefix aside" {
    add_bed("Bed 2", 4);
    assert find_bed("bed 2").name == "Bed 2";
    assert find_bed("2").name == "Bed 2";
    assert find_bed("  BED   2 ").room == 4;
}

test "plants are found by their plural too" {
    seed();
    assert find_plant("tomatoes").name == "tomato";
    assert find_plant("Beans").name == "bean";
    assert find_plant("radishes").name == "radish";
}

test "a wrong name raises UnknownName" {
    seed();
    add_bed("north", 3);
    for attempt in ["bed", "plant", "planting"] {
        try {
            if attempt == "bed" {
                find_bed("south");
            } elif attempt == "plant" {
                find_plant("kale");
            } else {
                find_planting(42);
            }
            assert False, f"no error for a wrong {attempt}";
        } except UnknownName {}
    }
}

test "a second bed of the same name, or one with no room, is refused" {
    add_bed("north", 3);
    for (name, room) in [("North", 2), ("east", 0), ("  ", 2)] {
        try {
            add_bed(name, room);
            assert False, f"{name} {room} was not refused";
        } except Refused {}
    }
    assert len(beds()) == 1;
}

test "planting fills a bed and is refused past its room" {
    seed();
    add_bed("north", 5);
    pl = put_in("north", "tomato", 3, "2026-05-01");
    assert pl.num == 1
        and pl.count == 3
        and pl.planted == "2026-05-01"
        and pl.watered == "2026-05-01";
    assert room_left(find_bed("north")) == 2;
    try {
        put_in("north", "basil", 3, "2026-05-01");
        assert False, "planted past the room";
    } except Refused {}
    assert put_in("north", "basil", 2).num == 2;
    assert room_left(find_bed("north")) == 0;
}

test "a plant that harms a neighbour is refused unless forced" {
    seed();
    add_bed("north", 10);
    put_in("north", "tomato", 2);
    assert clashes(find_plant("fennel"), find_bed("north")) == ["tomato"];
    assert clashes(find_plant("potato"), find_bed("north")) == ["tomato"];
    try {
        put_in("north", "fennel", 1);
        assert False, "fennel went in beside tomato";
    } except Refused {}
    assert len(plantings()) == 1;
    put_in("north", "fennel", 1, "", True);
    assert len(plantings()) == 2;
}

test "pairs can be added, and contradictions are refused" {
    seed();
    add_plant("kale", 3, 55);
    assert add_pair("kale", "helps", "cabbage") == "kale helps cabbage";
    assert helps(find_plant("kale"), find_plant("cabbage"));
    assert not helps(find_plant("cabbage"), find_plant("kale"));
    for (a, rel, b) in [
        ("kale", "harms", "cabbage"),
        ("kale", "helps", "cabbage"),
        ("kale", "likes", "bean"),
        ("kale", "helps", "kale"),
    ] {
        try {
            add_pair(a, rel, b);
            assert False, f"{a} {rel} {b} was not refused";
        } except Refused {}
    }
    try {
        add_pair("kale", "helps", "okra");
        assert False, "okra is no plant";
    } except UnknownName {}
}

test "watering and harvest days count from the right dates" {
    seed();
    add_bed("north", 5);
    pl = put_in("north", "tomato", 1, "2026-05-01");
    assert next_water(pl).isoformat() == "2026-05-03";
    assert harvest_day(pl).isoformat() == "2026-07-15";
    water(pl.num, "2026-05-10");
    assert next_water(pl).isoformat() == "2026-05-12";
}

test "today can be set, and a bad date is refused" {
    set_today("2026-03-04");
    assert today().isoformat() == "2026-03-04";
    try {
        set_today("March");
        assert False, "a bad date was taken";
    } except ValueError {}
}

test "taking a planting out and removing a bed" {
    seed();
    add_bed("north", 5);
    add_bed("south", 5);
    put_in("north", "tomato", 2);
    put_in("north", "basil", 1);
    put_in("south", "carrot", 4);
    assert take_out(1) == "2 tomato from north";
    assert [p.num for p in plantings()] == [2, 3];
    assert remove_bed("north") == "north and its 1 planting(s)";
    assert [b.name for b in beds()] == ["south"];
    assert [p.num for p in plantings()] == [3];
}

test "the garden is saved and loaded with everything in it" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "garden-saved.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    seed();
    add_plant("kale", 3, 55);
    add_pair("kale", "helps", "cabbage");
    add_bed("north", 5);
    put_in("north", "tomato", 2, "2026-05-01");
    water(1, "2026-05-02");
    save(path);
    with open(path) as f {
        data: dict[str, any] = json.load(f);
    }
    assert data["next"] == 2;
    assert {"name": "north", "room": 5} in data["beds"];
    assert ["kale", "cabbage"] in data["helps"];
    assert {
        "num": 1,
        "bed": "north",
        "plant": "tomato",
        "count": 2,
        "planted": "2026-05-01",
        "watered": "2026-05-02",
    }
        in data["plantings"];
}

test "a kept garden loads into the graph" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "garden-kept.json");
    with open(path, "w") as f {
        f.write(
            '{"next": 8, "plants": [{"name": "tomato", "water_every": 2, "harvest_after": 75}, '
            '{"name": "basil", "water_every": 2, "harvest_after": 60}], "beds": [{"name": "bed 1", '
            '"room": 6}], "helps": [["basil", "tomato"]], "harms": [], "plantings": [{"num": 7, '
            '"bed": "bed 1", "plant": "basil", "count": 2, "planted": "2026-04-01", "watered": '
            '"2026-04-03"}]}',
        );
    }
    load(path);
    assert [p.name for p in plants()] == ["basil", "tomato"];
    assert helps(find_plant("basil"), find_plant("tomato"));
    pl = find_planting(7);
    assert pl.count == 2 and pl.watered == "2026-04-03";
    assert bed_of(pl).name == "bed 1" and plant_of(pl).name == "basil";
    assert put_in("bed 1", "tomato", 1).num == 8;
}

test "a folder with no garden starts from the built-in list" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "no-garden-here.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    load(path);
    assert len(plants()) == len(BUILTIN_PLANTS);
    assert len(pairs()) == len(BUILTIN_HELPS) + len(BUILTIN_HARMS);
    assert beds() == [];
}
