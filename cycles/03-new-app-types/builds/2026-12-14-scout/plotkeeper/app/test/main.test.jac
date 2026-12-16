import os;
import tempfile;

test "help and good commands exit 0" {
    os.chdir(tempfile.mkdtemp(dir=os.environ["NEOJAC_TEST_DIR"]));
    assert run(["--help"]) == 0;
    for cmd in [
        "beds",
        "bed",
        "plants",
        "pairs",
        "plantings",
        "plant",
        "unplant",
        "water",
        "watered",
        "harvest",
        "fits",
        "companions",
        "affected",
        "chat",
    ] {
        assert run([cmd, "--help"]) == 0, cmd;
    }
    assert run(["beds"]) == 0;
    assert not os.path.exists("plotkeeper.json"), "reading made the file";
    assert run(["bed", "add", "bed 2", "8"]) == 0;
    assert os.path.exists("plotkeeper.json");
    assert run(["--today", "2026-06-01", "plant", "tomatoes", "2", "-n", "3"]) == 0;
    assert run(["--today", "2026-06-05", "water"]) == 0;
    assert run(["--today", "2026-06-05", "watered", "2"]) == 0;
    assert run(["fits", "bed 2"]) == 0;
    assert run(["affected", "basil"]) == 0;
    assert run(["companions", "basil"]) == 0;
    assert run(["harvest"]) == 0;
}

test "a wrong name exits 1 and changes nothing" {
    os.chdir(tempfile.mkdtemp(dir=os.environ["NEOJAC_TEST_DIR"]));
    assert run(["bed", "add", "bed 1", "4"]) == 0;
    assert run(["plant", "triffid", "bed 1"]) == 1;
    assert run(["plant", "tomato", "bed 7"]) == 1;
    assert run(["fits", "bed 7"]) == 1;
    assert run(["affected", "triffid"]) == 1;
    assert run(["bed", "add", "bed 1", "4"]) == 1;
    assert run(["--today", "someday", "water"]) == 1;
    load("plotkeeper.json");
    assert len(plantings_in(find_bed("bed 1"))) == 0;
}

test "a wrong command line exits 2" {
    os.chdir(tempfile.mkdtemp(dir=os.environ["NEOJAC_TEST_DIR"]));
    assert run([]) == 2;
    assert run(["dig"]) == 2;
    assert run(["plant", "tomato"]) == 2;
    assert run(["plant", "tomato", "bed 1", "-n", "three"]) == 2;
    assert run(["pairs", "add", "loves", "basil", "tomato"]) == 2;
}

test "a refused change exits 3, and --yes plants past a clash" {
    os.chdir(tempfile.mkdtemp(dir=os.environ["NEOJAC_TEST_DIR"]));
    assert run(["bed", "add", "bed 1", "4"]) == 0;
    assert run(["plant", "tomato", "bed 1", "-n", "2"]) == 0;
    assert run(["plant", "fennel", "bed 1"]) == 3;
    assert run(["plant", "basil", "bed 1", "-n", "3"]) == 3;
    assert run(["plant", "fennel", "bed 1", "--yes"]) == 0;
    load("plotkeeper.json");
    assert used(find_bed("bed 1")) == 3;
}

test "the garden is kept between runs" {
    os.chdir(tempfile.mkdtemp(dir=os.environ["NEOJAC_TEST_DIR"]));
    assert run(["bed", "add", "bed 1", "4"]) == 0;
    assert run(["plants", "add", "zucchini", "--water-every", "2", "--harvest-after", "50"]) == 0;
    assert run(["--today", "2026-06-01", "plant", "zucchini", "1", "-n", "2"]) == 0;
    clear();
    load("plotkeeper.json");
    p = plantings_in(find_bed("bed 1"))[0];
    assert (plant_of(p).name, p.count, p.planted) == ("zucchini", 2, "2026-06-01");
}
