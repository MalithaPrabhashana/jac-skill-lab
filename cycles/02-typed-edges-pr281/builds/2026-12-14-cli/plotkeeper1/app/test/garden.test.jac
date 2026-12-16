def empty_test_dir -> str {
    folder = os.environ["NEOJAC_TEST_DIR"];
    kept = os.path.join(folder, "plotkeeper.json");
    if os.path.exists(kept) {
        os.remove(kept);
    }
    return folder;
}

test "a new garden knows the starter plants and at least ten pairs" {
    g = starter_garden(os.path.join(empty_test_dir(), GARDEN_FILE));
    assert len(g.plants()) >= 10;
    pairs = sum([len(p.helps()) + len(p.harms()) for p in g.plants()]);
    assert pairs >= 10;
    assert g.plant("tomato") in g.plant("basil").helps();
    assert g.plant("tomato") in g.plant("fennel").harms();
    assert g.beds() == [];
}

test "beds are found by name, case and the word bed aside" {
    g = starter_garden("unused.json");
    g.add_bed("Bed 2", 4);
    assert g.bed("bed 2").name == "Bed 2";
    assert g.bed("2").name == "Bed 2";
    assert g.bed("  BED   2 ").name == "Bed 2";
    try {
        g.bed("bed 3");
        assert False, "no error";
    } except WrongName {}
    try {
        g.add_bed("bed 2", 3);
        assert False, "no error";
    } except WrongName {}
}

test "plants are found by their plural too" {
    g = starter_garden("unused.json");
    assert g.plant("Tomatoes").name == "tomato";
    assert g.plant("beans").name == "bean";
    assert g.plant("peas").name == "pea";
    try {
        g.plant("unicorn");
        assert False, "no error";
    } except WrongName {}
}

test "planting respects room and merges the same day" {
    g = starter_garden("unused.json");
    g.add_bed("Bed 1", 5);
    day = date(2026, 5, 1);
    g.put("Bed 1", "tomato", 2, day);
    g.put("bed 1", "tomatoes", 1, day);
    b = g.bed("Bed 1");
    assert len(b.plantings()) == 1;
    assert b.used() == 3 and b.free() == 2;
    try {
        g.put("Bed 1", "carrot", 3, day);
        assert False, "no error";
    } except Refused {}
    assert b.used() == 3;
}

test "a plant that harms a neighbour is refused unless forced" {
    g = starter_garden("unused.json");
    g.add_bed("Bed 1", 10);
    day = date(2026, 5, 1);
    g.put("Bed 1", "tomato", 2, day);
    assert g.conflicts(g.bed("Bed 1"), g.plant("fennel")) == ["fennel harms the tomato in Bed 1"];
    assert g.conflicts(g.bed("Bed 1"), g.plant("basil")) == [];
    try {
        g.put("Bed 1", "fennel", 1, day);
        assert False, "no error";
    } except Refused {}
    g.put("Bed 1", "fennel", 1, day, force=True);
    assert g.bed("Bed 1").used() == 3;
}

test "harm counts in both directions" {
    g = starter_garden("unused.json");
    g.add_bed("Bed 1", 10);
    g.put("Bed 1", "fennel", 1, date(2026, 5, 1));
    assert g.conflicts(g.bed("Bed 1"), g.plant("tomato")) == ["the fennel in Bed 1 harms tomato"];
}

test "taking out removes the newest first, and all when no count" {
    g = starter_garden("unused.json");
    g.add_bed("Bed 1", 10);
    g.put("Bed 1", "carrot", 2, date(2026, 5, 1));
    g.put("Bed 1", "carrot", 3, date(2026, 5, 9));
    assert g.take_out("Bed 1", "carrot", 4) == 4;
    left = g.bed("Bed 1").plantings();
    assert len(left) == 1 and left[0].count == 1 and left[0].planted == "2026-05-01";
    assert g.take_out("Bed 1", "carrot") == 1;
    assert g.bed("Bed 1").plantings() == [];
    try {
        g.take_out("Bed 1", "carrot");
        assert False, "no error";
    } except WrongName {}
}

test "new plants and pairs can be added" {
    g = starter_garden("unused.json");
    g.add_plant("Dill", 2, 40);
    assert g.plant("dill").water_every == 2;
    assert g.relate("dill", "helps", "cabbage") == "dill now helps cabbage";
    assert g.relate("dill", "helps", "cabbage") == "dill already helps cabbage";
    try {
        g.relate("dill", "harms", "cabbage");
        assert False, "no error";
    } except Refused {}
    try {
        g.relate("dill", "loves", "basil");
        assert False, "no error";
    } except Refused {}
}

test "the garden is kept in its file between loads" {
    folder = empty_test_dir();
    g = load_garden(folder);
    g.add_bed("Bed 1", 6);
    g.add_plant("dill", 2, 40);
    g.relate("dill", "harms", "carrot");
    g.put("Bed 1", "carrot", 2, date(2026, 4, 2));
    g.record_watering("Bed 1", "", date(2026, 4, 5));
    g.save();
    assert os.path.exists(os.path.join(folder, "plotkeeper.json"));
    again = load_garden(folder);
    t = again.bed("Bed 1").plantings()[0];
    assert t.count == 2 and t.plant().name == "carrot";
    assert t.planted == "2026-04-02" and t.watered == "2026-04-05";
    assert again.plant("carrot") in again.plant("dill").harms();
    assert len(again.plants()) == len(g.plants());
}

test "removing a bed removes its plantings" {
    g = starter_garden("unused.json");
    g.add_bed("Bed 1", 6);
    g.put("Bed 1", "carrot", 2, date(2026, 4, 2));
    assert g.remove_bed("bed 1") == 1;
    assert g.beds() == [] and g.plantings() == [];
}
