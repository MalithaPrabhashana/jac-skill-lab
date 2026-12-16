test "the built-in list knows at least ten pairs" {
    seed_builtins();
    assert len(BUILTIN_HELPS) + len(BUILTIN_HARMS) >= 10;
    pairs = 0;
    for p in plants() {
        pairs += len([p ->:Helps:->]) + len([p ->:Harms:->]);
    }
    assert pairs == len(BUILTIN_HELPS) + len(BUILTIN_HARMS);
    assert helps(find_plant("basil"), find_plant("tomato"));
    assert harms(find_plant("fennel"), find_plant("tomato"));
}

test "beds and plants are found by loose names" {
    seed_builtins();
    add_bed("Bed 2", 6);
    assert find_bed("bed 2").name == "bed 2";
    assert find_bed("2").name == "bed 2";
    assert find_bed("  BED   2 ").name == "bed 2";
    assert find_plant("Tomatoes").name == "tomato";
    assert find_plant("radishes").name == "radish";
    assert find_plant("beans").name == "bean";
}

test "a wrong name is WrongName" {
    seed_builtins();
    try {
        find_bed("nowhere");
        assert False, "no error for an unknown bed";
    } except WrongName {}
    try {
        find_plant("triffid");
        assert False, "no error for an unknown plant";
    } except WrongName {}
    add_bed("bed 1", 3);
    try {
        add_bed("BED 1", 3);
        assert False, "a taken bed name was accepted";
    } except WrongName {}
    try {
        add_plant("Tomato", 2, 70);
        assert False, "a taken plant name was accepted";
    } except WrongName {}
}

test "a bed holds no more than its room" {
    seed_builtins();
    add_bed("bed 1", 4);
    plant_in("tomato", "bed 1", 3, "2026-05-01", False);
    try {
        plant_in("basil", "bed 1", 2, "", False);
        assert False, "planted past the bed's room";
    } except Refused {}
    plant_in("basil", "bed 1", 1, "", False);
    assert used(find_bed("bed 1")) == 4;
}

test "a harmful neighbour is refused until asked again" {
    seed_builtins();
    add_bed("bed 1", 10);
    plant_in("tomato", "bed 1", 2, "", False);
    try {
        plant_in("fennel", "bed 1", 1, "", False);
        assert False, "fennel planted beside tomato without asking";
    } except Harmful as e {
        assert "fennel harms tomato" in str(e);
    }
    assert len(plantings_in(find_bed("bed 1"))) == 1;
    plant_in("potato", "bed 1", 1, "", True);
    assert used(find_bed("bed 1")) == 3;
}

test "a harm is seen from either side" {
    seed_builtins();
    add_bed("bed 1", 10);
    plant_in("fennel", "bed 1", 1, "", False);
    b = find_bed("bed 1");
    assert conflicts(b, find_plant("tomato")) == ["fennel harms tomato"];
    assert conflicts(b, find_plant("basil")) == [];
}

test "a planting keeps its count and dates" {
    seed_builtins();
    add_bed("bed 1", 10);
    there = plant_in("carrot", "bed 1", 3, "2026-04-02", False);
    assert there.count == 3;
    assert there.planted == "2026-04-02" and there.watered == "2026-04-02";
    assert plant_of(there).name == "carrot" and bed_of(there).name == "bed 1";
}

test "taking out part of a plant, then the rest" {
    seed_builtins();
    add_bed("bed 1", 10);
    plant_in("lettuce", "bed 1", 2, "2026-04-01", False);
    plant_in("lettuce", "bed 1", 3, "2026-04-08", False);
    assert unplant("lettuce", "bed 1", 4) == 4;
    left = plantings_in(find_bed("bed 1"));
    assert len(left) == 1 and left[0].count == 1 and left[0].planted == "2026-04-01";
    assert unplant("lettuce", "bed 1", 0) == 1;
    assert plantings_in(find_bed("bed 1")) == [];
    try {
        unplant("lettuce", "bed 1", 0);
        assert False, "took out what was not there";
    } except WrongName {}
}

test "removing a bed takes its plantings" {
    seed_builtins();
    add_bed("bed 1", 10);
    plant_in("pea", "bed 1", 4, "", False);
    assert remove_bed("1") == 4;
    assert beds() == [];
}

test "pairs are added once and cannot contradict" {
    seed_builtins();
    add_plant("nasturtium", 3, 50);
    assert add_pair("nasturtium", "helps", "cucumber") == "nasturtium helps cucumber";
    add_pair("nasturtium", "helps", "cucumber");
    assert len([find_plant("nasturtium") ->:Helps:->]) == 1;
    try {
        add_pair("nasturtium", "harms", "cucumber");
        assert False, "a plant both helps and harms another";
    } except Refused {}
    try {
        add_pair("nasturtium", "likes", "cucumber");
        assert False, "an unknown relation was accepted";
    } except Refused {}
}

test "watering records the date for the bed or one plant" {
    seed_builtins();
    add_bed("bed 1", 10);
    plant_in("tomato", "bed 1", 1, "2026-06-01", False);
    plant_in("basil", "bed 1", 1, "2026-06-01", False);
    assert water("bed 1", "basil", "2026-06-03") == 1;
    stamps = [there.watered for there in plantings_in(find_bed("bed 1"))];
    assert stamps == ["2026-06-01", "2026-06-03"];
    assert water("bed 1", "", "2026-06-04") == 2;
    try {
        water("bed 1", "carrot", "");
        assert False, "watered a plant the bed does not hold";
    } except WrongName {}
}

test "dates are checked and today can be set" {
    try {
        check_date("2026-02-30");
        assert False, "an impossible date was accepted";
    } except ValueError {}
    set_today("2026-07-04");
    assert today_iso() == "2026-07-04";
    assert check_date("") == "2026-07-04";
    assert str(due_on("2026-07-04", 3)) == "2026-07-07";
}

test "clearing the garden leaves nothing" {
    seed_builtins();
    add_bed("bed 1", 10);
    plant_in("tomato", "bed 1", 1, "", False);
    clear_garden();
    assert beds() == [] and plants() == [];
}
