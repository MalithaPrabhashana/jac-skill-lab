test "a new garden has the built-in plants and at least ten pairs" {
    seed_builtin();
    assert len(all_plants()) >= 10;
    pairs = sum([len([p ->:Helps:->]) + len([p ->:Harms:->]) for p in all_plants()]);
    assert pairs >= 10;
    assert helps(find_plant("basil"), find_plant("tomato"));
    assert harms(find_plant("fennel"), find_plant("tomato"));
    assert not helps(find_plant("tomato"), find_plant("fennel"));
}

test "beds are found by name, case and spacing aside, or by number" {
    add_bed("Bed 2", 4);
    assert find_bed("bed   2").name == "Bed 2";
    assert find_bed("2").name == "Bed 2";
    try {
        find_bed("bed 9");
        assert False, "found a bed that is not there";
    } except UnknownName {}
}

test "a bed's name is taken once, and its room is at least one" {
    add_bed("bed 1", 3);
    try {
        add_bed("BED 1", 5);
        assert False, "a second bed 1";
    } except Refused {}
    try {
        add_bed("bed 3", 0);
        assert False, "a bed with no room";
    } except BadValue {}
    assert len(all_beds()) == 1;
}

test "plants are found by their plural too" {
    seed_builtin();
    assert find_plant("tomatoes").name == "tomato";
    assert find_plant("Carrots").name == "carrot";
    try {
        find_plant("kale");
        assert False, "found kale";
    } except UnknownName {}
}

test "planting fills a bed up to its room" {
    seed_builtin();
    add_bed("bed 1", 4);
    plant_in("bed 1", "tomato", 3, "2026-05-01");
    assert used(find_bed("bed 1")) == 3;
    try {
        plant_in("bed 1", "basil", 2, "2026-05-01");
        assert False, "planted past the bed's room";
    } except Refused {}
    plant_in("bed 1", "basil", 1, "2026-05-01");
    assert used(find_bed("bed 1")) == 4;
}

test "a plant that harms a neighbour is refused unless planted anyway" {
    seed_builtin();
    add_bed("bed 1", 10);
    plant_in("bed 1", "tomato", 2, "2026-05-01");
    try {
        plant_in("bed 1", "fennel", 1, "2026-05-01");
        assert False, "fennel went in beside the tomatoes";
    } except Harmful as e {
        assert "fennel harms tomato" in str(e);
    }
    assert plants_in(find_bed("bed 1")) == [find_plant("tomato")];
    said = plant_in("bed 1", "fennel", 1, "2026-05-01", True);
    assert "Warning" in said;
    assert len(plants_in(find_bed("bed 1"))) == 2;
}

test "harm counts whichever way it goes" {
    seed_builtin();
    add_bed("bed 1", 10);
    plant_in("bed 1", "bean", 1, "2026-05-01");
    assert conflicts(find_bed("bed 1"), find_plant("onion")) == ["onion harms bean"];
    assert conflicts(find_bed("bed 1"), find_plant("corn")) == [];
}

test "unplanting takes the newest plantings first" {
    seed_builtin();
    add_bed("bed 1", 10);
    plant_in("bed 1", "carrot", 2, "2026-04-01");
    plant_in("bed 1", "carrot", 3, "2026-05-01");
    unplant("bed 1", "carrots", 4);
    left = plantings_in(find_bed("bed 1"));
    assert len(left) == 1 and left[0].count == 1 and left[0].planted == "2026-04-01";
    try {
        unplant("bed 1", "carrot", 5);
        assert False, "took out more than was there";
    } except Refused {}
    unplant("bed 1", "carrot");
    assert plantings_in(find_bed("bed 1")) == [];
    try {
        unplant("bed 1", "carrot");
        assert False, "took out carrots that are gone";
    } except UnknownName {}
}

test "watering is recorded per planting, never before it was planted" {
    seed_builtin();
    add_bed("bed 1", 10);
    plant_in("bed 1", "tomato", 1, "2026-05-01");
    plant_in("bed 1", "basil", 1, "2026-05-10");
    mark_watered("bed 1", "", "2026-05-05");
    got = {plant_of(p).name: p.watered for p in plantings_in(find_bed("bed 1"))};
    assert got == {"tomato": "2026-05-05", "basil": "2026-05-10"};
    mark_watered("bed 1", "tomato", "2026-05-07");
    try {
        mark_watered("bed 1", "lettuce", "2026-05-07");
        assert False, "watered lettuce that is not there";
    } except UnknownName {}
}

test "removing a bed takes its plantings with it" {
    seed_builtin();
    add_bed("bed 1", 10);
    plant_in("bed 1", "tomato", 2, "2026-05-01");
    assert remove_bed("bed 1") == "Removed bed 'bed 1' and its 1 planting.";
    assert all_beds() == [] and all_plantings() == [];
}

test "new plants and pairs can be added, and a pair can change its mind" {
    seed_builtin();
    add_plant("Kale", 3, 55);
    assert find_plant("kale").water_every == 3;
    try {
        add_plant("kale", 3, 55);
        assert False, "a second kale";
    } except Refused {}
    add_pair("kale", "helps", "bean", True);
    assert helps(find_plant("kale"), find_plant("bean"));
    assert helps(find_plant("bean"), find_plant("kale"));
    add_pair("kale", "harms", "bean");
    assert harms(find_plant("kale"), find_plant("bean"));
    assert not helps(find_plant("kale"), find_plant("bean"));
    try {
        add_pair("kale", "likes", "bean");
        assert False, "a pair that is neither";
    } except BadValue {}
}

test "dates are checked" {
    assert parse_day("2026-12-16").day == 16;
    try {
        parse_day("12/16/2026");
        assert False, "took a date it should not";
    } except BadValue {}
}
