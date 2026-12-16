def snapshot -> list[str] {
    rows = [f"bed {b.name} {b.room}" for b in beds()];
    rows.extend([f"plant {p.name} {p.water_every} {p.harvest_after}" for p in plants()]);
    rows.extend([f"pair {r.a} {r.kind} {r.b}" for r in pairs()]);
    rows.extend([
        f"planting {t.id} {bed_of(t).name} {plant_of(t).name} {t.count} {t.planted} {t.watered}"
        for t in all_plantings()
    ]);
    return rows;
}

test "a new garden has the built-in plants and at least ten pairs" {
    load(os.path.join(os.environ["NEOJAC_TEST_DIR"], "none.json"));
    assert len(plants()) >= 10;
    assert len(pairs()) >= 10;
    assert len(beds()) == 0;
    assert helps(find_plant("basil"), find_plant("tomato"));
    assert harms(find_plant("potato"), find_plant("tomato"));
}

test "names are found loosely: case, plurals, 'bed N'" {
    seed();
    add_bed("Bed 2", 5);
    assert find_plant("Tomatoes").name == "tomato";
    assert find_plant("bean").name == "beans";
    assert find_bed("2").name == "Bed 2";
    assert find_bed("bed 2").name == "Bed 2";
    try {
        find_bed("bed 9");
        assert False, "no error";
    } except NotFound {}
    try {
        find_plant("kale");
        assert False, "no error";
    } except NotFound {}
}

test "planting fills a bed and refuses past its room" {
    seed();
    add_bed("b", 4);
    p = put("tomato", "b", 3, "2026-12-01", False);
    assert p.count == 3 and used(find_bed("b")) == 3;
    try {
        put("basil", "b", 2, "2026-12-01", False);
        assert False, "no error";
    } except Refused {}
    put("basil", "b", 1, "2026-12-01", False);
    assert used(find_bed("b")) == 4;
}

test "planting next to a harmful plant needs anyway" {
    seed();
    add_bed("b", 10);
    put("potato", "b", 1, "2026-12-01", False);
    try {
        put("tomato", "b", 1, "2026-12-01", False);
        assert False, "no error";
    } except Conflict as e {
        assert "potato" in str(e);
    }
    assert used(find_bed("b")) == 1;
    put("tomato", "b", 1, "2026-12-01", True);
    assert used(find_bed("b")) == 2;
}

test "the same plant on the same day joins one planting" {
    seed();
    add_bed("b", 10);
    a = put("carrot", "b", 1, "2026-12-01", False);
    b = put("carrot", "b", 2, "2026-12-01", False);
    assert a.id == b.id and b.count == 3;
    put("carrot", "b", 1, "2026-12-02", False);
    assert len(plantings_in(find_bed("b"))) == 2;
}

test "removing takes some or all, newest first" {
    seed();
    add_bed("b", 10);
    put("carrot", "b", 2, "2026-12-01", False);
    put("carrot", "b", 3, "2026-12-05", False);
    assert take("carrot", "b", 4) == 4;
    left = plantings_in(find_bed("b"));
    assert len(left) == 1 and left[0].count == 1 and left[0].planted == "2026-12-01";
    assert take("carrots", "b", 0) == 1;
    assert len(plantings_in(find_bed("b"))) == 0;
    try {
        take("carrot", "b", 0);
        assert False, "no error";
    } except NotFound {}
}

test "a bed with plants is not removed" {
    seed();
    add_bed("b", 10);
    put("carrot", "b", 1, "2026-12-01", False);
    try {
        remove_bed("b");
        assert False, "no error";
    } except Refused {}
    take("carrot", "b", 0);
    remove_bed("b");
    assert len(beds()) == 0;
}

test "new plants and pairs can be added, not twice" {
    seed();
    add_plant("Kale", 3, 60);
    r = relate("kale", "helps", "tomato");
    assert r.a == "kale" and r.kind == "helps" and r.b == "tomato";
    assert helps(find_plant("kale"), find_plant("tomato"));
    for (a, kind, b) in [
        ("kale", "helps", "tomato"),
        ("kale", "harms", "tomato"),
        ("kale", "grows", "tomato"),
        ("kale", "helps", "kale"),
    ] {
        try {
            relate(a, kind, b);
            assert False, f"no error for {a} {kind} {b}";
        } except Refused {}
    }
    try {
        add_plant("kale", 1, 1);
        assert False, "no error";
    } except Refused {}
}

test "watering records the day on the plantings chosen" {
    seed();
    add_bed("b", 10);
    put("carrot", "b", 1, "2026-12-01", False);
    put("basil", "b", 1, "2026-12-01", False);
    done = water("b", "basil", "2026-12-03");
    assert len(done) == 1 and done[0].watered == "2026-12-03";
    assert len(water("b", "", "2026-12-04")) == 2;
}

test "dates are checked" {
    assert check_day("2026-02-03") == "2026-02-03";
    try {
        check_day("tomorrow");
        assert False, "no error";
    } except Refused {}
}

test "the garden is kept in its file and read back the same" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "plotkeeper.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    load(path);
    add_bed("bed 1", 6);
    add_plant("kale", 3, 60);
    relate("kale", "harms", "basil");
    put("kale", "bed 1", 2, "2026-12-01", False);
    water("bed 1", "", "2026-12-02");
    save(path);
    before = (snapshot(), len(pairs()));
    clear();
    assert len(plants()) == 0;
    load(path);
    assert (snapshot(), len(pairs())) == before;
    t = plantings_in(find_bed("bed 1"))[0];
    assert plant_of(t).name == "kale" and t.count == 2 and t.watered == "2026-12-02";
    assert harms(find_plant("kale"), find_plant("basil"));
}
