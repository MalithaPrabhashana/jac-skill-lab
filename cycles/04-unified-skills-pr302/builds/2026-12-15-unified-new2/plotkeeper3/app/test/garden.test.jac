test "a new garden is seeded with plants and at least ten pairs, and saved" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "seed.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    open_garden(path);
    assert os.path.exists(path);
    assert len(plants()) >= 10;
    pairs = 0;
    for p in plants() {
        pairs += len([p ->:Helps:->]) + len([p ->:Harms:->]);
    }
    assert pairs >= 10;
    assert helps(find_plant("basil"), find_plant("tomato"));
    assert harms(find_plant("potato"), find_plant("tomato"));
    assert beds() == [];
}

test "beds and plantings are written to the file" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "write.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    open_garden(path);
    add_bed("Bed 2", 6);
    plant_in("tomatoes", "2", 3, "2026-05-01");
    with open(path) as f {
        data = json.loads(f.read());
    }
    assert str(data["beds"][0]["name"]) == "bed 2";
    assert int(data["beds"][0]["room"]) == 6;
    row = data["beds"][0]["plantings"][0];
    assert str(row["plant"]) == "tomato";
    assert int(row["count"]) == 3;
    assert str(row["planted"]) == "2026-05-01";
}

test "names are found by number, case and plural" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "names.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    open_garden(path);
    add_bed("Bed 3", 4);
    assert find_bed("3").name == "bed 3";
    assert find_bed("BED 3").name == "bed 3";
    assert find_plant("Tomatoes").name == "tomato";
    assert find_plant("radishes").name == "radish";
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
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "room.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    open_garden(path);
    add_bed("small", 3);
    plant_in("lettuce", "small", 2);
    try {
        plant_in("radish", "small", 2);
        assert False, "no error";
    } except Refused {}
    assert free_room(find_bed("small")) == 1;
    try {
        add_bed("small", 5);
        assert False, "no error";
    } except Refused {}
}

test "planting beside a plant it harms needs anyway" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "harm.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    open_garden(path);
    add_bed("b", 10);
    plant_in("tomato", "b", 2);
    try {
        plant_in("potato", "b", 1);
        assert False, "no error";
    } except HarmfulNeighbour as e {
        assert "potato harms tomato" in str(e);
    }
    assert used_room(find_bed("b")) == 2;
    plant_in("potato", "b", 1, "", True);
    assert used_room(find_bed("b")) == 3;
}

test "planting the same plant on the same day adds to it" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "merge.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    open_garden(path);
    add_bed("b", 10);
    plant_in("bean", "b", 2, "2026-04-01");
    plant_in("bean", "b", 1, "2026-04-01");
    plant_in("bean", "b", 1, "2026-04-02");
    counts = [pl.count for pl in plantings_in(find_bed("b"))];
    assert counts == [3, 1];
}

test "removing takes some or all of a plant" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "remove.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    open_garden(path);
    add_bed("b", 10);
    plant_in("pea", "b", 3, "2026-04-01");
    plant_in("pea", "b", 2, "2026-04-05");
    assert remove_from("b", "pea", 3) == 3;
    assert [pl.count for pl in plantings_in(find_bed("b"))] == [2];
    try {
        remove_from("b", "pea", 5);
        assert False, "no error";
    } except Refused {}
    assert remove_from("b", "pea") == 2;
    assert plantings_in(find_bed("b")) == [];
    try {
        remove_from("b", "pea");
        assert False, "no error";
    } except UnknownName {}
    remove_bed("b");
    assert beds() == [];
}

test "a bed with plantings is not removed" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "removebed.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    open_garden(path);
    add_bed("b", 10);
    plant_in("pea", "b", 1);
    try {
        remove_bed("b");
        assert False, "no error";
    } except Refused {}
    assert len(beds()) == 1;
}

test "watering moves the next watering on" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "water.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    open_garden(path);
    add_bed("b", 10);
    pl = plant_in("tomato", "b", 1, "2026-06-01");
    plant_in("basil", "b", 1, "2026-06-01");
    assert water_due(pl).isoformat() == "2026-06-03";
    assert harvest_due(pl).isoformat() == "2026-08-15";
    assert record_watering("b", "tomato", "2026-06-04") == 1;
    assert water_due(pl).isoformat() == "2026-06-06";
    assert record_watering("b", "", "2026-06-05") == 2;
}

test "pairs can be added and forgotten" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "pairs.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    open_garden(path);
    add_plant("kale", 3, 55);
    assert add_pair("dill", "helps", "kale") == "dill helps kale";
    assert helps(find_plant("dill"), find_plant("kale"));
    try {
        add_pair("dill", "harms", "kale");
        assert False, "no error";
    } except Refused {}
    remove_pair("dill", "helps", "kale");
    assert not helps(find_plant("dill"), find_plant("kale"));
    try {
        remove_pair("dill", "helps", "kale");
        assert False, "no error";
    } except UnknownName {}
}
