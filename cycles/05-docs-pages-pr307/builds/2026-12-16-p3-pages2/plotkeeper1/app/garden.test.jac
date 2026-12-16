import json;

def fresh(name: str) -> str {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], name);
    if os.path.exists(path) {
        os.remove(path);
    }
    open_garden(path);
    return path;
}

test "a new garden starts with the built-in plants and at least 10 pairs" {
    fresh("starter.json");
    assert len(all_plants()) == len(STARTER_PLANTS);
    pairs = 0;
    for p in all_plants() {
        pairs += len([p ->:Helps:->]) + len([p ->:Harms:->]);
    }
    assert pairs >= 10;
    assert helps(find_plant("basil"), find_plant("tomato"));
    assert harms(find_plant("fennel"), find_plant("tomato"));
    assert all_beds() == [];
}

test "names are found whatever their case, and plants by their plural" {
    fresh("names.json");
    add_bed("Bed 2", 4);
    assert find_bed("bed 2").name == "Bed 2";
    assert find_plant("Tomatoes").name == "tomato";
    assert find_plant("radishes").name == "radish";
    assert find_plant("strawberries").name == "strawberry";
    assert find_plant("beans").name == "bean";
}

test "a wrong name raises UnknownName and lists the known ones" {
    fresh("unknown.json");
    add_bed("bed 1", 4);
    try {
        find_bed("bed 9");
        assert False, "no error";
    } except UnknownName as e {
        assert "bed 1" in str(e);
    }
    try {
        find_plant("triffid");
        assert False, "no error";
    } except UnknownName as e {
        assert "tomato" in str(e);
    }
}

test "beds refuse a second bed of the same name and no room" {
    fresh("beds.json");
    add_bed("bed 1", 4);
    for (name, room) in [("BED 1", 3), ("bed 2", 0), ("  ", 3)] {
        try {
            add_bed(name, room);
            assert False, f"added {name}";
        } except GardenError {}
    }
    assert len(all_beds()) == 1;
}

test "planting fills a bed up to its room and no further" {
    path = fresh("room.json");
    add_bed("bed 1", 5);
    plant_in("bed 1", "tomato", 3, date(2026, 5, 1), False);
    plant_in("bed 1", "basil", 2, date(2026, 5, 1), False);
    assert room_used(find_bed("bed 1")) == 5;
    try {
        plant_in("bed 1", "marigold", 1, date(2026, 5, 1), False);
        assert False, "planted past the room";
    } except GardenError as e {
        assert "room for 0 more" in str(e);
    }
}

test "a plant that harms, or is harmed by, a neighbour is refused unless asked anyway" {
    fresh("clash.json");
    add_bed("bed 1", 10);
    plant_in("bed 1", "tomato", 2, date(2026, 5, 1), False);
    for name in ["fennel", "potato"] {
        try {
            plant_in("bed 1", name, 1, date(2026, 5, 1), False);
            assert False, f"planted {name}";
        } except Clash as e {
            assert f"{name} harms tomato" in str(e);
        }
    }
    add_bed("bed 2", 10);
    plant_in("bed 2", "fennel", 1, date(2026, 5, 1), False);
    try {
        plant_in("bed 2", "tomato", 1, date(2026, 5, 1), False);
        assert False, "planted next to what harms it";
    } except Clash {}
    plant_in("bed 1", "fennel", 1, date(2026, 5, 1), True);
    assert "fennel" in [plant_of(p).name for p in plantings_in(find_bed("bed 1"))];
}

test "unplant takes every planting of a plant out of its bed" {
    fresh("unplant.json");
    add_bed("bed 1", 10);
    plant_in("bed 1", "carrot", 2, date(2026, 5, 1), False);
    plant_in("bed 1", "carrot", 3, date(2026, 5, 9), False);
    plant_in("bed 1", "onion", 1, date(2026, 5, 9), False);
    assert unplant("bed 1", "carrots") == 5;
    assert [plant_of(p).name for p in plantings_in(find_bed("bed 1"))] == ["onion"];
    try {
        unplant("bed 1", "carrot");
        assert False, "took out what was not there";
    } except GardenError {}
}

test "watering a bed, or one plant in it, moves its last watering" {
    fresh("water.json");
    add_bed("bed 1", 10);
    plant_in("bed 1", "carrot", 2, date(2026, 5, 1), False);
    plant_in("bed 1", "onion", 1, date(2026, 5, 1), False);
    assert water("bed 1", "onion", date(2026, 5, 3)) == 1;
    got = {plant_of(p).name: p.watered for p in plantings_in(find_bed("bed 1"))};
    assert got == {"carrot": date(2026, 5, 1), "onion": date(2026, 5, 3)};
    assert water("bed 1", "", date(2026, 5, 4)) == 2;
}

test "new plants and pairs are added and not doubled" {
    fresh("pairs.json");
    add_plant("Kale", 3, 55);
    assert find_plant("kale").water_days == 3;
    add_pair("kale", False, "bean");
    add_pair("kale", False, "bean");
    assert len([find_plant("kale") ->:Harms:->]) == 1;
    try {
        add_pair("kale", True, "bean");
        assert False, "kale both helps and harms bean";
    } except GardenError {}
    try {
        add_plant("kale", 2, 2);
        assert False, "a second kale";
    } except GardenError {}
}

test "the garden is kept in its file and read back the same" {
    path = fresh("kept.json");
    add_bed("bed 1", 6);
    add_plant("kale", 3, 55);
    add_pair("kale", True, "onion");
    plant_in("bed 1", "kale", 2, date(2026, 4, 2), False);
    water("bed 1", "", date(2026, 4, 5));
    save_garden();
    before = describe_beds() + describe_pairs("") + describe_plants();
    with open(path) as f {
        kept: any = json.load(f);
    }
    assert kept["beds"][0]["plantings"][0]["plant"] == "kale";
    open_garden(path);
    assert describe_beds() + describe_pairs("") + describe_plants() == before;
    assert len(all_beds()) == 1;
    assert len(all_plants()) == len(STARTER_PLANTS) + 1;
}

test "removing a bed removes what is planted in it" {
    fresh("removebed.json");
    add_bed("bed 1", 6);
    plant_in("bed 1", "carrot", 2, date(2026, 4, 2), False);
    assert remove_bed("bed 1") == 1;
    assert all_beds() == [];
    assert all_plantings() == [];
}
