test "the built-in garden has plants and at least ten pairs" {
    seed();
    assert len(plants()) >= 10;
    pairs = sum([len(helps(p)) + len([p ->:Harms:->]) for p in plants()]);
    assert pairs >= 10;
    assert find_plant("basil") in helped_by(find_plant("tomato"));
    assert find_plant("potato") in enemies(find_plant("tomato"));
}

test "names are found by plural, case and bed number" {
    seed();
    add_bed("Bed 2", 4);
    assert find_plant("Tomatoes").name == "tomato";
    assert find_plant("radishes").name == "radish";
    assert find_bed("2").name == "bed 2";
    assert find_bed("BED 2").name == "bed 2";
    try {
        find_bed("bed 9");
        assert False, "no error";
    } except UnknownName {}
    try {
        find_plant("kale");
        assert False, "no error";
    } except UnknownName {}
}

test "a bed takes no more than its room" {
    seed();
    add_bed("bed 1", 3);
    put("tomato", "bed 1", 2, "2026-05-01", False);
    try {
        put("basil", "bed 1", 2, "2026-05-01", False);
        assert False, "no error";
    } except Refused {}
    assert used(find_bed("bed 1")) == 2;
}

test "a harmful neighbour is refused unless forced" {
    seed();
    add_bed("bed 1", 6);
    put("tomato", "bed 1", 1, "2026-05-01", False);
    try {
        put("potato", "bed 1", 1, "2026-05-01", False);
        assert False, "no error";
    } except Refused {}
    assert conflicts(find_plant("potato"), find_bed("bed 1")) == ["tomato"];
    put("potato", "bed 1", 1, "2026-05-01", True);
    assert used(find_bed("bed 1")) == 2;
}

test "planting the same plant the same day adds to it" {
    seed();
    add_bed("bed 1", 6);
    put("tomato", "bed 1", 1, "2026-05-01", False);
    put("tomato", "bed 1", 2, "2026-05-01", False);
    put("tomato", "bed 1", 1, "2026-05-03", False);
    counts = sorted([p.count for p in plantings_in(find_bed("bed 1"))]);
    assert counts == [1, 3];
}

test "taking out removes the latest planted first" {
    seed();
    add_bed("bed 1", 6);
    put("tomato", "bed 1", 2, "2026-05-01", False);
    put("tomato", "bed 1", 2, "2026-05-09", False);
    assert take_out("tomato", "bed 1", 3) == 3;
    left = plantings_in(find_bed("bed 1"));
    assert len(left) == 1 and left[0].planted == "2026-05-01" and left[0].count == 1;
    assert take_out("tomatoes", "1", None) == 1;
    assert plantings_in(find_bed("bed 1")) == [];
}

test "new plants and pairs" {
    seed();
    add_plant("Kale", 3, 55);
    assert add_pair("kale", "harms", "tomato") == "kale harms tomato";
    assert find_plant("tomato") in enemies(find_plant("kale"));
    for (a, how, b) in [
        ("kale", "harms", "tomato"),
        ("kale", "helps", "tomato"),
        ("kale", "likes", "basil"),
        ("kale", "helps", "kale"),
    ] {
        try {
            add_pair(a, how, b);
            assert False, f"{a} {how} {b} was taken";
        } except Refused {}
    }
    try {
        add_plant("kale", 3, 55);
        assert False, "no error";
    } except Refused {}
}

test "watering is recorded per bed or per plant" {
    seed();
    add_bed("bed 1", 6);
    put("tomato", "bed 1", 1, "2026-05-01", False);
    put("basil", "bed 1", 1, "2026-05-01", False);
    assert record_watering("bed 1", "basil", "2026-05-04") == 1;
    assert [p.watered for p in plantings_in(find_bed("bed 1")) if kind_of(p).name == "tomato"] == [
        "2026-05-01",
    ];
    assert record_watering("bed 1", "", "2026-05-05") == 2;
    try {
        record_watering("bed 1", "carrot", "2026-05-05");
        assert False, "no error";
    } except UnknownName {}
}

test "removing a bed removes what is in it" {
    seed();
    add_bed("bed 1", 6);
    put("tomato", "bed 1", 2, "2026-05-01", False);
    assert remove_bed("1") == "bed 1";
    assert beds() == [];
    assert plantings_of(find_plant("tomato")) == [];
}
