import os;

def garden_file(name: str) -> str {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], name);
    if os.path.exists(path) {
        os.remove(path);
    }
    return path;
}

test "help is shown with status 0" {
    path = garden_file("help.json");
    assert run(["--help"], path) == 0;
    assert run(["plant", "--help"], path) == 0;
    assert run(["affected", "-h"], path) == 0;
    assert not os.path.exists(path);
}

test "a wrong command line is status 2" {
    path = garden_file("usage.json");
    assert run([], path) == 2;
    assert run(["frobnicate"], path) == 2;
    assert run(["add-bed", "bed 1"], path) == 2;
    assert run(["add-bed", "bed 1", "lots"], path) == 2;
    assert run(["plant", "bed 1", "tomato", "--on", "tuesday"], path) == 2;
    assert run(["--today", "soon", "water"], path) == 2;
    assert run(["add-pair", "basil", "loves", "tomato"], path) == 2;
}

test "a wrong name is status 1" {
    path = garden_file("names.json");
    assert run(["add-bed", "bed 1", "4"], path) == 0;
    assert run(["plant", "bed 9", "tomato"], path) == 1;
    assert run(["plant", "bed 1", "triffid"], path) == 1;
    assert run(["suggest", "bed 9"], path) == 1;
    assert run(["affected", "triffid"], path) == 1;
    assert run(["pairs", "triffid"], path) == 1;
    assert run(["remove-bed", "bed 9"], path) == 1;
}

test "a refused change is status 1 and changes nothing" {
    path = garden_file("refused.json");
    assert run(["add-bed", "bed 1", "4"], path) == 0;
    assert run(["plant", "bed 1", "tomato", "3"], path) == 0;
    with open(path) as f {
        before = f.read();
    }
    assert run(["plant", "bed 1", "fennel"], path) == 1;
    assert run(["plant", "bed 1", "basil", "2"], path) == 1;
    assert run(["add-bed", "BED 1", "2"], path) == 1;
    with open(path) as f {
        assert f.read() == before;
    }
    assert run(["plant", "bed 1", "fennel", "--anyway"], path) == 0;
}

test "the garden is kept between runs" {
    path = garden_file("kept.json");
    assert run(["add-bed", "bed 2", "8"], path) == 0;
    assert run(["plant", "bed 2", "tomatoes", "3", "--on", "2026-05-01"], path) == 0;
    assert run(["add-plant", "kale", "--water", "3", "--harvest", "55"], path) == 0;
    assert run(["add-pair", "kale", "helps", "tomato"], path) == 0;
    assert run(["plant", "bed 2", "kale", "2"], path) == 0;
    assert run(["--today", "2026-05-03", "watered", "bed 2", "tomato"], path) == 0;
    for question in [
        ["beds"],
        ["plants"],
        ["pairs"],
        ["water"],
        ["harvest"],
        ["suggest", "bed 2"],
        ["affected", "kale"],
    ] {
        assert run(question, path) == 0, " ".join(question);
    }
    open_garden(path);
    bed = find_bed("bed 2");
    got = {plant_of(p).name: (p.count, p.watered.isoformat()) for p in plantings_in(bed)};
    assert got["tomato"] == (3, "2026-05-03");
    assert got["kale"][0] == 2;
    assert helps(find_plant("kale"), find_plant("tomato"));
    assert run(["unplant", "bed 2", "kale"], path) == 0;
    assert run(["remove-bed", "bed 2"], path) == 0;
    open_garden(path);
    assert run(["beds"], path) == 0;
}
