glob DAY: date = date(2026, 5, 1);

def starter -> Bed {
    seed_garden();
    return add_bed("bed 1", 6);
}

def names(effects: list[Effect]) -> list[str] {
    return sorted([f"{e.bed}:{e.plant}" for e in effects]);
}

def scratch_path(name: str) -> str {
    found = os.path.join(os.environ["NEOJAC_TEST_DIR"], name);
    if os.path.exists(found) {
        os.remove(found);
    }
    return found;
}

test "a new garden has the starter plants and at least ten pairs" {
    seed_garden();
    assert len(all_plants()) == len(STARTER_PLANTS);
    assert len(all_pairs()) >= 10;
    assert helps(find_plant("basil"), find_plant("tomato"));
    assert harms(find_plant("potato"), find_plant("tomato"));
    assert all_beds() == [];
}

test "beds are found by name, ignoring case, spacing and a missing 'bed'" {
    seed_garden();
    add_bed("bed 2", 4);
    assert find_bed("Bed 2").name == "bed 2";
    assert find_bed("  BED   2 ").name == "bed 2";
    assert find_bed("2").name == "bed 2";
    try {
        find_bed("bed 9");
        assert False, "no error";
    } except UnknownName {}
}

test "plants are found by their plural too" {
    seed_garden();
    assert find_plant("tomatoes").name == "tomato";
    assert find_plant("Radishes").name == "radish";
    assert find_plant("beans").name == "bean";
    try {
        find_plant("kale");
        assert False, "no error";
    } except UnknownName {}
}

test "a bed name is taken once and a bed needs room" {
    starter();
    for bad in [("BED 1", 3), ("1", 3), ("bed 5", 0), ("  ", 2)] {
        try {
            add_bed(bad[0], bad[1]);
            assert False, f"{bad} was accepted";
        } except Refused {}
    }
}

test "planting fills a bed and is refused past its room" {
    bed = starter();
    sow("bed 1", "tomato", 4, DAY);
    assert used(bed) == 4 and room_left(bed) == 2;
    try {
        sow("bed 1", "basil", 3, DAY);
        assert False, "over the bed's room";
    } except Refused {}
    assert room_left(bed) == 2;
}

test "planting the same plant on the same day adds to one planting" {
    bed = starter();
    sow("bed 1", "tomato", 1, DAY);
    sow("bed 1", "tomatoes", 2, DAY);
    sow("bed 1", "tomato", 1, DAY + timedelta(days=3));
    counts = [p.count for p in plantings_in(bed)];
    assert counts == [3, 1];
}

test "planting next to a plant it harms is refused until asked anyway" {
    bed = starter();
    sow("bed 1", "tomato", 2, DAY);
    try {
        sow("bed 1", "potato", 1, DAY);
        assert False, "no warning";
    } except HarmWarning as e {
        assert "potato harms tomato" in str(e);
    }
    assert used(bed) == 2;
    sow("bed 1", "potato", 1, DAY, anyway=True);
    assert used(bed) == 3;
}

test "a plant harmed by what is there is warned of too" {
    starter();
    add_plant("fennel", 3, 60);
    sow("bed 1", "fennel", 1, DAY);
    add_pair("fennel", "harms", "lettuce");
    clashes = conflicts(find_bed("bed 1"), find_plant("lettuce"));
    assert [describe_conflict(c) for c in clashes] == ["fennel harms lettuce"];
}

test "pairs are added once, between known plants" {
    seed_garden();
    before = len(all_pairs());
    add_pair("basil", "helps", "lettuce");
    assert len(all_pairs()) == before + 1;
    for (a, how, b) in [
        ("basil", "helps", "lettuce"),
        ("basil", "harms", "lettuce"),
        ("basil", "likes", "corn"),
        ("basil", "helps", "basil"),
    ] {
        try {
            add_pair(a, how, b);
            assert False, f"{a} {how} {b} was accepted";
        } except Refused {}
    }
    try {
        add_pair("kale", "helps", "basil");
        assert False, "unknown plant";
    } except UnknownName {}
    assert [p.other for p in all_pairs("lettuce") if p.helper == "basil"] == ["lettuce"];
}

test "unplanting takes the latest first, or all" {
    bed = starter();
    sow("bed 1", "tomato", 2, DAY);
    sow("bed 1", "tomato", 2, DAY + timedelta(days=5));
    assert unplant("bed 1", "tomato", 3) == 3;
    left = plantings_in(bed);
    assert len(left) == 1 and left[0].count == 1 and left[0].planted == DAY;
    assert unplant("bed 1", "tomato") == 1;
    assert plantings_in(bed) == [];
    try {
        unplant("bed 1", "tomato");
        assert False, "nothing left to take";
    } except UnknownName {}
}

test "removing a bed removes its plantings" {
    starter();
    sow("bed 1", "basil", 2, DAY);
    assert remove_bed("bed 1") == 2;
    assert all_beds() == [] and every_planting() == [];
}

test "what needs water counts from the last watering" {
    starter();
    sow("bed 1", "tomato", 1, DAY);
    sow("bed 1", "onion", 1, DAY);
    assert needs_water(DAY + timedelta(days=1)) == [];
    due = needs_water(DAY + timedelta(days=2));
    assert [plant_of(p).name for p in due] == ["tomato"];
    mark_watered("bed 1", "tomato", DAY + timedelta(days=2));
    assert needs_water(DAY + timedelta(days=2)) == [];
    assert [plant_of(p).name for p in needs_water(DAY + timedelta(days=4))] == ["tomato", "onion"];
    mark_watered("bed 1", "", DAY + timedelta(days=4));
    assert needs_water(DAY + timedelta(days=4)) == [];
}

test "what is ready to harvest counts from planting" {
    starter();
    sow("bed 1", "radish", 1, DAY);
    sow("bed 1", "tomato", 1, DAY);
    assert ready_to_harvest(DAY + timedelta(days=27)) == [];
    assert [plant_of(p).name for p in ready_to_harvest(DAY + timedelta(days=28))] == ["radish"];
    assert len(ready_to_harvest(DAY + timedelta(days=80))) == 2;
}

test "what fits keeps out plants that harm or are harmed, helpers first" {
    starter();
    sow("bed 1", "tomato", 2, DAY);
    fit = what_fits("bed 1");
    assert fit.room == 4;
    good = [c.plant for c in fit.good];
    bad = [x.plant for x in fit.bad];
    assert "potato" in bad and "cabbage" in bad;
    assert "potato" not in good and "cabbage" not in good;
    assert set(good[:3]) == {"basil", "carrot", "marigold"};
    basil = [c for c in fit.good if c.plant == "basil"][0];
    assert basil.helps == ["tomato"];
    assert len(good) + len(bad) == len(all_plants());
}

test "removing a plant affects what it helps, and what those help, each once" {
    starter();
    add_bed("bed 2", 10);
    sow("bed 2", "marigold", 1, DAY);
    sow("bed 2", "bean", 2, DAY);
    sow("bed 2", "corn", 2, DAY);
    sow("bed 2", "squash", 2, DAY);
    sow("bed 2", "lettuce", 1, DAY);
    effects = affected_by_removal("marigold");
    assert names(effects) == ["bed 2:bean", "bed 2:corn", "bed 2:squash"];
    assert [e.helped_by for e in effects if e.plant == "bean"] == ["marigold"];
}

test "the chain goes as far as it goes and stops at a cycle" {
    seed_garden();
    add_bed("long", 20);
    chain = ["kale", "leek", "mint", "okra", "rue"];
    for n in chain {
        add_plant(n, 3, 50);
        sow("long", n, 1, DAY);
    }
    for i in range(len(chain) - 1) {
        add_pair(chain[i], "helps", chain[i + 1]);
    }
    add_pair("rue", "helps", "leek");
    add_pair("rue", "helps", "kale");
    effects = affected_by_removal("kale");
    assert names(effects) == ["long:leek", "long:mint", "long:okra", "long:rue"];
}

test "help counts only between plantings that share a bed" {
    starter();
    add_bed("bed 2", 6);
    sow("bed 1", "basil", 1, DAY);
    sow("bed 2", "tomato", 1, DAY);
    assert affected_by_removal("basil") == [];
    sow("bed 1", "tomato", 1, DAY);
    assert names(affected_by_removal("basil")) == ["bed 1:tomato"];
    assert affected_by_removal("basil", "bed 1") != [];
    try {
        affected_by_removal("basil", "bed 2");
        assert False, "no basil in bed 2";
    } except UnknownName {}
}

test "the garden is saved and loaded with everything in it" {
    path = scratch_path("garden.json");
    starter();
    add_plant("kale", 3, 55);
    add_pair("kale", "helps", "onion");
    sow("bed 1", "kale", 2, DAY);
    mark_watered("bed 1", "kale", DAY + timedelta(days=1));
    save_garden(path);
    seed_garden();
    assert all_beds() == [];
    load_garden(path);
    bed = find_bed("bed 1");
    assert bed.size == 6;
    p = plantings_in(bed)[0];
    assert plant_of(p).name == "kale" and p.count == 2;
    assert p.planted == DAY and p.watered == DAY + timedelta(days=1);
    assert helps(find_plant("kale"), find_plant("onion"));
    assert len(all_plants()) == len(STARTER_PLANTS) + 1;
}

test "a missing file starts the starter garden, and a broken one is an error" {
    path = scratch_path("none.json");
    load_garden(path);
    assert len(all_plants()) == len(STARTER_PLANTS);
    assert not os.path.exists(path);
    broken = scratch_path("broken.json");
    with open(broken, "w") as f {
        f.write("{\"plants\": 3}");
    }
    try {
        load_garden(broken);
        assert False, "broken file loaded";
    } except GardenError {}
}
