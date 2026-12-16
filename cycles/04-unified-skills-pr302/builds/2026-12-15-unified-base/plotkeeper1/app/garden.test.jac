import os;

def scratch(name: str) -> str {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], name);
    if os.path.exists(path) {
        os.remove(path);
    }
    return path;
}

test "a new garden starts with the built-in plants and at least 10 pairs" {
    load(scratch("none.json"));
    assert len(plants()) >= 10;
    assert len(pairs()) >= 10;
    assert ("basil", "helps", "tomato") in pairs();
    assert ("fennel", "harms", "tomato") in pairs();
    assert beds() == [];
}

test "names are found loosely: case, plurals and bed numbers" {
    seed();
    add_bed("Bed 2", 6);
    assert find_bed("bed 2").name == "Bed 2";
    assert find_bed("2").name == "Bed 2";
    assert find_plant("Tomatoes").name == "tomato";
    assert find_plant("beans").name == "beans";
    assert find_plant("bean").name == "beans";
}

test "a wrong name raises NotFound" {
    seed();
    add_bed("bed 1", 4);
    try {
        find_bed("bed 9");
        assert False, "no error";
    } except NotFound {}
    try {
        find_plant("kale");
        assert False, "no error";
    } except NotFound {}
}

test "planting counts against the bed's room" {
    seed();
    add_bed("bed 1", 4);
    plant_in("bed 1", "tomato", 3, "2026-12-01", False);
    assert used(find_bed("bed 1")) == 3;
    try {
        plant_in("bed 1", "basil", 2, "2026-12-01", False);
        assert False, "no error";
    } except Refused {}
    assert used(find_bed("bed 1")) == 3;
}

test "planting the same plant on the same day adds to one planting" {
    seed();
    add_bed("bed 1", 8);
    plant_in("bed 1", "tomato", 2, "2026-12-01", False);
    plant_in("bed 1", "tomato", 1, "2026-12-01", False);
    plant_in("bed 1", "tomato", 1, "2026-12-05", False);
    counts = [p.count for p in plantings_in(find_bed("bed 1"))];
    assert counts == [3, 1];
}

test "planting next to a plant it harms is refused unless asked anyway" {
    seed();
    add_bed("bed 1", 8);
    plant_in("bed 1", "tomato", 2, "2026-12-01", False);
    try {
        plant_in("bed 1", "fennel", 1, "2026-12-01", False);
        assert False, "no error";
    } except HarmfulNeighbours as e {
        assert "fennel harms tomato" in str(e);
    }
    assert len(plantings_in(find_bed("bed 1"))) == 1;
    plant_in("bed 1", "fennel", 1, "2026-12-01", True);
    assert len(plantings_in(find_bed("bed 1"))) == 2;
}

test "harm is checked in both directions" {
    seed();
    add_bed("bed 1", 8);
    plant_in("bed 1", "fennel", 1, "2026-12-01", False);
    try {
        plant_in("bed 1", "tomato", 1, "2026-12-01", False);
        assert False, "no error";
    } except HarmfulNeighbours {}
}

test "bad numbers and dates are bad values" {
    seed();
    add_bed("bed 1", 8);
    for bad in [
        lambda { plant_in("bed 1", "tomato", 0, "2026-12-01", False); },
        lambda { plant_in("bed 1", "tomato", 1, "2026-13-40", False); },
        lambda { add_bed("bed 2", 0); },
        lambda { add_plant("kale", 0, 50); },
    ] {
        try {
            bad();
            assert False, "no error";
        } except BadValue {}
    }
}

test "the user can add plants and pairs, but not contradictory ones" {
    seed();
    add_plant("kale", 3, 55);
    assert add_pair("kale", "helps", "beans") == "kale helps beans";
    assert ("kale", "helps", "beans") in pairs();
    try {
        add_pair("kale", "harms", "beans");
        assert False, "no error";
    } except Refused {}
    try {
        add_plant("Kale", 2, 40);
        assert False, "no error";
    } except Refused {}
}

test "taking plants out removes from the newest planting first" {
    seed();
    add_bed("bed 1", 8);
    plant_in("bed 1", "tomato", 2, "2026-12-01", False);
    plant_in("bed 1", "tomato", 2, "2026-12-05", False);
    assert remove_planting("bed 1", "tomato", 3) == 3;
    left = plantings_in(find_bed("bed 1"));
    assert [(p.count, p.planted) for p in left] == [(1, "2026-12-01")];
    assert remove_planting("bed 1", "tomato", 0) == 1;
    assert plantings_in(find_bed("bed 1")) == [];
}

test "removing a bed removes it and its plantings" {
    seed();
    add_bed("bed 1", 8);
    add_bed("bed 2", 8);
    plant_in("bed 1", "tomato", 2, "2026-12-01", False);
    assert remove_bed("1") == "bed 1";
    assert [b.name for b in beds()] == ["bed 2"];
    assert all_plantings() == [];
}

test "watering is recorded for a bed or one plant in it" {
    seed();
    add_bed("bed 1", 8);
    plant_in("bed 1", "tomato", 2, "2026-12-01", False);
    plant_in("bed 1", "basil", 1, "2026-12-01", False);
    mark_watered("bed 1", "basil", "2026-12-03");
    assert [p.watered for p in plantings_in(find_bed("bed 1"))] == ["", "2026-12-03"];
    mark_watered("bed 1", "", "2026-12-04");
    assert [p.watered for p in plantings_in(find_bed("bed 1"))] == ["2026-12-04", "2026-12-04"];
}

test "the garden is saved and loaded again as it was" {
    path = scratch("garden.json");
    load(path);
    add_bed("bed 1", 6);
    add_plant("kale", 3, 55);
    add_pair("kale", "harms", "basil");
    plant_in("bed 1", "tomato", 3, "2026-12-01", False);
    mark_watered("bed 1", "tomato", "2026-12-02");
    save(path);
    before = (len(plants()), sorted(pairs()), [describe_planting(p) for p in all_plantings()]);
    load(path);
    after = (len(plants()), sorted(pairs()), [describe_planting(p) for p in all_plantings()]);
    assert before == after;
    assert find_plant("kale").water_every == 3;
    assert find_bed("bed 1").room == 6;
}
