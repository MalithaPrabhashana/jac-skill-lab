import os;

def fresh(tag: str) -> str {
    folder = os.path.join(os.environ.get("NEOJAC_TEST_DIR", "."), "garden-" + tag);
    os.makedirs(folder, exist_ok=True);
    path = os.path.join(folder, "plotkeeper.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    open_garden(path);
    return path;
}

test "a new garden starts with the built-in plants and at least ten pairs" {
    fresh("seed");
    assert len(plants()) >= 10;
    pairs = sum([len([p ->:Helps:->]) + len([p ->:Harms:->]) for p in plants()]);
    assert pairs >= 10, f"only {pairs} pairs";
    assert helps(find_plant("basil"), find_plant("tomato"));
    assert harms(find_plant("fennel"), find_plant("tomato"));
    assert beds() == [];
}

test "beds are found by name, with or without the word bed, in any case" {
    fresh("beds");
    make_bed("Bed 2", 4);
    assert find_bed("bed 2").room == 4;
    assert find_bed("2").name == "bed 2";
    assert find_bed("  BED   2 ").name == "bed 2";
    try {
        find_bed("bed 9");
        assert False, "no error";
    } except UnknownName {}
    try {
        make_bed("bed 2", 3);
        assert False, "no error";
    } except Refused {}
    try {
        make_bed("bed 3", 0);
        assert False, "no error";
    } except Refused {}
}

test "plants are found by their plural too" {
    fresh("plurals");
    assert find_plant("tomatoes").name == "tomato";
    assert find_plant("Beans").name == "bean";
    assert find_plant("radishes").name == "radish";
    try {
        find_plant("kale");
        assert False, "no error";
    } except UnknownName {}
}

test "planting fills a bed up to its room and no further" {
    fresh("room");
    make_bed("bed 1", 5);
    put("tomato", "bed 1", 3, "2026-05-01");
    put("tomato", "bed 1", 1, "2026-05-01");
    assert len(plantings_in(find_bed("bed 1"))) == 1, "same plant, same day: one planting";
    assert used(find_bed("bed 1")) == 4;
    try {
        put("basil", "bed 1", 2);
        assert False, "no error";
    } except Refused {}
    assert free(find_bed("bed 1")) == 1;
}

test "planting next to a plant it harms is refused unless anyway" {
    fresh("harm");
    make_bed("bed 1", 10);
    put("tomato", "bed 1", 2);
    try {
        put("potato", "bed 1", 1);
        assert False, "no error";
    } except Harmful as e {
        assert "potato harms tomato" in str(e) and "tomato harms potato" in str(e);
    }
    assert [plant_of(p).name for p in plantings_in(find_bed("bed 1"))] == ["tomato"];
    try {
        put("fennel", "bed 1", 1);
        assert False, "a plant that harms a neighbour one way is refused too";
    } except Harmful {}
    put("potato", "bed 1", 1, "", True);
    assert sorted([plant_of(p).name for p in plantings_in(find_bed("bed 1"))]) == [
        "potato",
        "tomato",
    ];
}

test "unplanting takes the most recent first, and all without a count" {
    fresh("pull");
    make_bed("bed 1", 10);
    put("carrot", "bed 1", 2, "2026-04-01");
    put("carrot", "bed 1", 3, "2026-05-01");
    assert pull("carrot", "bed 1", 4) == 4;
    held = plantings_in(find_bed("bed 1"));
    assert len(held) == 1 and held[0].count == 1 and held[0].planted == "2026-04-01";
    assert pull("carrots", "1") == 1;
    assert plantings_in(find_bed("bed 1")) == [];
    try {
        pull("carrot", "bed 1");
        assert False, "no error";
    } except UnknownName {}
}

test "watering records the day for a bed or one plant in it" {
    fresh("water");
    make_bed("bed 1", 10);
    put("carrot", "bed 1", 1, "2026-05-01");
    put("lettuce", "bed 1", 1, "2026-05-01");
    water_bed("bed 1", "lettuce", "2026-05-03");
    days = {plant_of(p).name: p.watered for p in plantings_in(find_bed("bed 1"))};
    assert days == {"carrot": "2026-05-01", "lettuce": "2026-05-03"};
    water_bed("bed 1", "", "2026-05-04");
    assert all([p.watered == "2026-05-04" for p in plantings_in(find_bed("bed 1"))]);
    try {
        water_bed("bed 1", "", "May 4");
        assert False, "no error";
    } except BadDate {}
}

test "relations are added once, and never both help and harm" {
    fresh("relate");
    make_plant("kale", 3, 60);
    assert relate("kale", "helps", "tomato") == "kale now helps tomato";
    assert relate("kale", "helps", "tomato") == "kale already helps tomato";
    try {
        relate("kale", "harms", "tomato");
        assert False, "no error";
    } except Refused {}
    try {
        relate("kale", "likes", "bean");
        assert False, "no error";
    } except Refused {}
    try {
        relate("kale", "helps", "kale");
        assert False, "no error";
    } except Refused {}
}

test "removing a bed removes its plantings" {
    fresh("drop");
    make_bed("bed 1", 10);
    put("carrot", "bed 1", 2);
    put("onion", "bed 1", 1);
    assert drop_bed("1") == 2;
    assert beds() == [];
    assert all_plantings() == [];
}

test "the garden is kept in its file and comes back the same" {
    path = fresh("keep");
    make_bed("bed 1", 6);
    make_plant("kale", 3, 60);
    relate("kale", "helps", "tomato");
    put("tomato", "bed 1", 3, "2026-05-01");
    water_bed("bed 1", "", "2026-05-02");
    keep();
    before = snapshot();
    open_garden(path);
    assert snapshot() == before;
    assert len(beds()) == 1, "loading again replaces what was in memory";
    assert find_plant("kale").water_every == 3;
    assert helps(find_plant("kale"), find_plant("tomato"));
}
