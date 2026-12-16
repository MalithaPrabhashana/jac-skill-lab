test "a new garden knows the built-in plants and at least ten pairs" {
    forget_all();
    seed();
    assert len(plants()) >= 10;
    assert len(pairs("helps")) + len(pairs("harms")) >= 10;
    assert ("basil", "tomato") in pairs("helps");
    assert ("fennel", "tomato") in pairs("harms");
    assert beds() == [];
}

test "names are found loosely: case, plurals and a bed prefix" {
    forget_all();
    seed();
    add_bed("2", 6);
    assert find_bed("Bed 2").name == "2";
    assert find_plant("Tomatoes").name == "tomato";
    assert find_plant("radishes").name == "radish";
    try {
        find_bed("7");
        assert False, "no error";
    } except BadName {}
    try {
        find_plant("triffid");
        assert False, "no error";
    } except BadName {}
}

test "a bed name is taken once" {
    forget_all();
    seed();
    add_bed("herbs", 4);
    try {
        add_bed("Herbs", 2);
        assert False, "no error";
    } except BadName {}
}

test "planting fills a bed and refuses past its room" {
    forget_all();
    seed();
    add_bed("2", 4);
    put("tomato", "2", 3, "2026-05-01", False);
    assert used(find_bed("2")) == 3;
    try {
        put("basil", "2", 2, "2026-05-01", False);
        assert False, "no error";
    } except Refused {}
    put("basil", "2", 1, "2026-05-01", False);
    assert free(find_bed("2")) == 0;
}

test "the same plant on the same day in one bed is one planting" {
    forget_all();
    seed();
    add_bed("1", 10);
    put("tomato", "1", 2, "2026-05-01", False);
    put("tomato", "1", 1, "2026-05-01", False);
    put("tomato", "1", 1, "2026-05-02", False);
    counts = [p.count for p in plantings_in(find_bed("1"))];
    assert counts == [3, 1];
}

test "a bad neighbour is refused unless asked for anyway, both ways round" {
    forget_all();
    seed();
    add_bed("1", 10);
    put("tomato", "1", 1, "2026-05-01", False);
    try {
        put("fennel", "1", 1, "2026-05-01", False);
        assert False, "no error";
    } except Harmful as e {
        assert "fennel harms tomato" in str(e);
    }
    add_bed("2", 10);
    put("fennel", "2", 1, "2026-05-01", False);
    try {
        put("tomato", "2", 1, "2026-05-01", False);
        assert False, "no error";
    } except Harmful {}
    put("fennel", "1", 1, "2026-05-01", True);
    assert "fennel" in [plant_of(p).name for p in plantings_in(find_bed("1"))];
}

test "taking out removes the oldest first and all by default" {
    forget_all();
    seed();
    add_bed("1", 10);
    put("carrot", "1", 2, "2026-05-01", False);
    put("carrot", "1", 3, "2026-05-08", False);
    assert take_out("carrot", "1", 3) == 3;
    left = plantings_in(find_bed("1"));
    assert [(p.count, p.planted) for p in left] == [(2, "2026-05-08")];
    assert take_out("carrots", "1", 0) == 2;
    assert plantings_in(find_bed("1")) == [];
    try {
        take_out("carrot", "1", 0);
        assert False, "no error";
    } except BadName {}
}

test "removing a bed removes its plantings" {
    forget_all();
    seed();
    add_bed("1", 10);
    put("carrot", "1", 2, "2026-05-01", False);
    assert remove_bed("1") == 2;
    assert beds() == [];
    assert all_plantings() == [];
}

test "a pair is helps or harms, never both, and never with itself" {
    forget_all();
    seed();
    add_plant("pepper", 2, 70);
    assert relate("basil", "helps", "pepper") == "basil helps pepper";
    assert relate("basil", "helps", "peppers") == "basil already helps pepper";
    for (a, how, b) in [
        ("basil", "harms", "pepper"),
        ("basil", "helps", "basil"),
        ("basil", "likes", "pepper"),
    ] {
        try {
            relate(a, how, b);
            assert False, f"no error for {a} {how} {b}";
        } except Refused {}
    }
}

test "what needs water counts days since the last watering" {
    forget_all();
    seed();
    add_bed("1", 10);
    put("tomato", "1", 1, "2026-05-01", False);
    put("onion", "1", 1, "2026-05-01", False);
    assert needs_water("2026-05-01") == [];
    due = needs_water("2026-05-03");
    assert [(d.plant, d.days) for d in due] == [("tomato", 2)];
    assert water("1", "tomato", "2026-05-03") == 1;
    assert needs_water("2026-05-03") == [];
    assert [d.plant for d in needs_water("2026-05-05")] == ["tomato", "onion"];
    water("1", "", "2026-05-05");
    assert needs_water("2026-05-05") == [];
}

test "what is ready to harvest counts days since planting" {
    forget_all();
    seed();
    add_bed("1", 10);
    put("radish", "1", 4, "2026-05-01", False);
    put("tomato", "1", 1, "2026-05-01", False);
    assert ready_to_harvest("2026-05-25") == [];
    ready = ready_to_harvest("2026-05-28");
    assert [(d.plant, d.count, d.days) for d in ready] == [("radish", 4, 2)];
}

test "what fits puts good neighbours first and bad ones last" {
    forget_all();
    seed();
    add_bed("1", 10);
    put("tomato", "1", 1, "2026-05-01", False);
    fits = what_fits("1");
    verdicts = {f.plant: f.verdict for f in fits};
    assert verdicts["basil"] == "good";
    assert verdicts["carrot"] == "good";
    assert verdicts["fennel"] == "bad";
    assert verdicts["potato"] == "bad";
    assert verdicts["lettuce"] == "fine";
    order = [f.verdict for f in fits];
    assert order == sorted(order, key=lambda (v: str) -> int { ["good", "fine", "bad"].index(v) });
}

test "removal follows helpers of helpers, each once, through a cycle" {
    forget_all();
    seed();
    add_bed("1", 20);
    add_bed("2", 20);
    put("basil", "1", 1, "2026-05-01", False);
    put("tomato", "1", 2, "2026-05-01", False);
    put("carrot", "1", 3, "2026-05-01", False);
    put("onion", "1", 4, "2026-05-01", False);
    put("lettuce", "1", 1, "2026-05-01", False);
    put("carrot", "2", 5, "2026-05-01", False);
    hit = affected_by_removal("basil", "");
    names = [plant_of(p).name for p in hit];
    assert names == ["tomato", "carrot", "onion"];
    assert all([bed_of(p).name == "1" for p in hit]);
    assert [plant_of(p).name for p in affected_by_removal("onion", "1")] == ["carrot"];
    assert affected_by_removal("lettuce", "") == [];
    try {
        affected_by_removal("basil", "2");
        assert False, "no error";
    } except BadName {}
}

test "the garden is kept in its file and read back the same" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "kept.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    load(path);
    add_bed("2", 6);
    add_plant("pepper", 2, 70);
    relate("basil", "helps", "pepper");
    put("tomato", "2", 3, "2026-05-01", False);
    water("2", "", "2026-05-03");
    save(path);
    before = (
        [(b.name, b.room) for b in beds()],
        [(p.name, p.water_days, p.harvest_days) for p in plants()],
        pairs("helps"),
        pairs("harms"),
        [
            (bed_of(p).name, plant_of(p).name, p.count, p.planted, p.watered)
            for p in all_plantings()
        ],
    );
    load(path);
    after = (
        [(b.name, b.room) for b in beds()],
        [(p.name, p.water_days, p.harvest_days) for p in plants()],
        pairs("helps"),
        pairs("harms"),
        [
            (bed_of(p).name, plant_of(p).name, p.count, p.planted, p.watered)
            for p in all_plantings()
        ],
    );
    assert before == after;
    assert after[4] == [("2", "tomato", 3, "2026-05-01", "2026-05-03")];
}
