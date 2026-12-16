test "a missing file starts the built-in garden" {
    folder = os.path.join(os.environ["NEOJAC_TEST_DIR"], "store-missing");
    os.makedirs(folder, exist_ok=True);
    path = os.path.join(folder, "plotkeeper.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    load(path);
    assert beds() == [];
    assert find_plant("tomato").water_every == 2;
    assert not os.path.exists(path);
}

test "the garden comes back as it was saved" {
    folder = os.path.join(os.environ["NEOJAC_TEST_DIR"], "store-round");
    os.makedirs(folder, exist_ok=True);
    path = os.path.join(folder, "plotkeeper.json");
    seed_builtins();
    add_bed("bed 1", 6);
    add_bed("bed 2", 4);
    add_plant("zucchini", 2, 50);
    add_pair("zucchini", "harms", "potato");
    plant_in("tomato", "bed 1", 3, "2026-05-01", False);
    plant_in("zucchini", "bed 2", 1, "2026-05-02", False);
    water("bed 1", "", "2026-05-03");
    before = to_data();
    save(path);
    load(path);
    assert to_data() == before;
    assert len(beds()) == 2;
    assert harms(find_plant("zucchini"), find_plant("potato"));
    assert plantings_in(find_bed("bed 1"))[0].watered == "2026-05-03";
}

test "loading twice does not double the garden" {
    folder = os.path.join(os.environ["NEOJAC_TEST_DIR"], "store-twice");
    os.makedirs(folder, exist_ok=True);
    path = os.path.join(folder, "plotkeeper.json");
    seed_builtins();
    add_bed("bed 1", 6);
    save(path);
    load(path);
    load(path);
    assert len(beds()) == 1;
    assert len(plants()) == len(BUILTIN_PLANTS);
}

test "an unreadable file is BadFile" {
    folder = os.path.join(os.environ["NEOJAC_TEST_DIR"], "store-bad");
    os.makedirs(folder, exist_ok=True);
    path = os.path.join(folder, "plotkeeper.json");
    with open(path, "w") as f {
        f.write("{not json");
    }
    try {
        load(path);
        assert False, "a broken file was read";
    } except BadFile {}
    with open(path, "w") as f {
        f.write("{\"plants\": []}");
    }
    try {
        load(path);
        assert False, "a file without beds was read";
    } except BadFile {}
}
