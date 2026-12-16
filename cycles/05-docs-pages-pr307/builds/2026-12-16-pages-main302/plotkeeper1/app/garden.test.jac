import os;

def fresh_path(name: str) -> str {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], name);
    if os.path.exists(path) {
        os.remove(path);
    }
    return path;
}

test "a new garden knows the built-in plants and at least ten pairs" {
    g = new_garden();
    assert len(list_plants(g)) == len(BUILT_IN_PLANTS);
    assert len(list_pairs(g)) >= 10;
    assert len([v for v in list_pairs(g) if v.relation == "harms"]) >= 5;
    assert list_beds(g) == [];
}

test "beds are added once, and need a name and room" {
    g = new_garden();
    b = add_bed(g, "bed 1", 4);
    assert b.name == "bed 1" and b.room == 4 and b.used == 0;
    try {
        add_bed(g, "Bed 1", 3);
        assert False, "a second bed 1";
    } except WrongName {}
    try {
        add_bed(g, "bed 2", 0);
        assert False, "a bed with no room";
    } except BadValue {}
}

test "names are found loosely: case, plurals, and a bed by its number" {
    g = new_garden();
    add_bed(g, "bed 2", 4);
    assert find_bed(g, "2").name == "bed 2";
    assert find_bed(g, "BED 2").name == "bed 2";
    assert find_plant(g, "Tomatoes").name == "tomato";
    assert find_plant(g, "beans").name == "bean";
    try {
        find_plant(g, "kale");
        assert False, "kale is not built in";
    } except WrongName {}
    try {
        find_bed(g, "bed 9");
        assert False, "there is no bed 9";
    } except WrongName {}
}

test "planting fills a bed up to its room" {
    g = new_garden();
    add_bed(g, "bed 1", 3);
    v = plant(g, "bed 1", "tomato", 2, "2026-05-01");
    assert v.plant == "tomato" and v.count == 2 and v.planted == "2026-05-01";
    try {
        plant(g, "bed 1", "basil", 2, "2026-05-01");
        assert False, "no room for two more";
    } except Clash {
        assert False, "no room is not a clash";
    } except Refused {}
    assert list_beds(g)[0].used == 2;
}

test "a harmful neighbour is refused until confirmed" {
    g = new_garden();
    add_bed(g, "bed 1", 6);
    plant(g, "bed 1", "tomato", 2, "2026-05-01");
    try {
        plant(g, "bed 1", "potato", 1, "2026-05-02");
        assert False, "tomato harms potato";
    } except Clash as e {
        assert "tomato harms potato" in str(e);
    }
    assert list_beds(g)[0].used == 2;
    plant(g, "bed 1", "potato", 1, "2026-05-02", confirmed=True);
    assert list_beds(g)[0].used == 3;
}

test "harm counts in both directions" {
    g = new_garden();
    add_bed(g, "bed 1", 6);
    plant(g, "bed 1", "potato", 1, "2026-05-01");
    try {
        plant(g, "bed 1", "tomato", 1, "2026-05-01");
        assert False, "tomato harms potato, so tomato next to potato is a clash";
    } except Clash {}
}

test "the same plant on the same day is one planting" {
    g = new_garden();
    add_bed(g, "bed 1", 9);
    plant(g, "bed 1", "basil", 1, "2026-05-01");
    plant(g, "bed 1", "basil", 2, "2026-05-01");
    plant(g, "bed 1", "basil", 1, "2026-05-03");
    counts = [v.count for v in list_beds(g)[0].plantings];
    assert counts == [3, 1], f"got {counts}";
}

test "unplanting takes the oldest first, and all when no count is given" {
    g = new_garden();
    add_bed(g, "bed 1", 9);
    plant(g, "bed 1", "basil", 2, "2026-05-03");
    plant(g, "bed 1", "basil", 2, "2026-05-01");
    gone = unplant(g, "bed 1", "basil", 3);
    assert sum([v.count for v in gone]) == 3;
    left = list_beds(g)[0].plantings;
    assert len(left) == 1 and left[0].count == 1 and left[0].planted == "2026-05-03";
    unplant(g, "bed 1", "basil");
    assert list_beds(g)[0].plantings == [];
    try {
        unplant(g, "bed 1", "basil");
        assert False, "no basil left";
    } except WrongName {}
}

test "watering is recorded per plant or for the whole bed" {
    g = new_garden();
    add_bed(g, "bed 1", 9);
    plant(g, "bed 1", "basil", 1, "2026-05-01");
    plant(g, "bed 1", "carrot", 1, "2026-05-01");
    mark_watered(g, "bed 1", "basil", "2026-05-04");
    watered = {v.plant: v.watered for v in list_beds(g)[0].plantings};
    assert watered == {"basil": "2026-05-04", "carrot": "2026-05-01"};
    mark_watered(g, "bed 1", "all", "2026-05-05");
    assert {v.watered for v in list_beds(g)[0].plantings} == {"2026-05-05"};
}

test "pairs are added by name, and only as helps or harms" {
    g = new_garden();
    add_plant(g, "Kale", 3, 60);
    v = add_pair(g, "kale", "helps", "beans");
    assert (v.first, v.relation, v.second) == ("kale", "helps", "bean");
    try {
        add_pair(g, "kale", "loves", "bean");
        assert False, "loves is no relation";
    } except BadValue {}
    try {
        add_pair(g, "kale", "helps", "kale");
        assert False, "a plant cannot help itself";
    } except BadValue {}
}

test "dates must be real dates" {
    assert check_date(" 2026-02-28 ") == "2026-02-28";
    try {
        check_date("2026-02-30");
        assert False, "there is no 30 February";
    } except BadValue {}
}

test "a garden saved and loaded again is the same garden" {
    path = fresh_path("roundtrip.json");
    g = new_garden();
    add_plant(g, "kale", 3, 60);
    add_pair(g, "kale", "harms", "tomato");
    add_bed(g, "bed 1", 5);
    plant(g, "bed 1", "kale", 2, "2026-05-01");
    mark_watered(g, "bed 1", "kale", "2026-05-03");
    save_garden(g, path);
    h = load_garden(path);
    assert [(p.name, p.water_days, p.harvest_days) for p in list_plants(h)] == [
        (p.name, p.water_days, p.harvest_days)
        for p in list_plants(g)
    ];
    assert sorted([(v.first, v.relation, v.second) for v in list_pairs(h)])
        == sorted([(v.first, v.relation, v.second) for v in list_pairs(g)]);
    bed = list_beds(h)[0];
    assert (bed.name, bed.room, bed.used) == ("bed 1", 5, 2);
    assert (bed.plantings[0].plant, bed.plantings[0].planted, bed.plantings[0].watered)
        == ("kale", "2026-05-01", "2026-05-03");
}

test "a missing file is a new garden" {
    path = fresh_path("missing.json");
    g = load_garden(path);
    assert list_beds(g) == [] and len(list_pairs(g)) >= 10;
    assert not os.path.exists(path);
}
