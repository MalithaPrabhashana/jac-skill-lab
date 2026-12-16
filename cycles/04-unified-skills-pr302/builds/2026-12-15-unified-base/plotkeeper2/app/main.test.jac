import from garden { plantings_in, harms }
import os;

def exit_status(argv: list[str]) -> int {
    try {
        return run(argv);
    } except SystemExit as e {
        return int(e.code) if e.code is not None else 0;
    }
}

def in_test_dir {
    os.chdir(os.environ["NEOJAC_TEST_DIR"]);
    for name in ["plotkeeper.json", "plotkeeper.json.tmp"] {
        if os.path.exists(name) {
            os.remove(name);
        }
    }
}

test "a command that works exits 0 and the garden is kept in the current folder" {
    in_test_dir();
    assert not os.path.exists("plotkeeper.json");
    assert exit_status(["add-bed", "bed 2", "4"]) == 0;
    assert os.path.exists("plotkeeper.json");
    assert exit_status(["plant", "tomatoes", "2", "-n", "3", "--date", "2026-05-01"]) == 0;
    assert exit_status(["watered", "bed 2", "--date", "2026-05-02"]) == 0;
    load_garden();
    bed = find_bed("bed 2");
    assert bed.room == 4;
    assert [(plant_of(p).name, p.count) for p in plantings_in(bed)] == [("tomato", 3)];
    assert exit_status(["beds"]) == 0;
    assert exit_status(["water", "--date", "2026-05-10"]) == 0;
    assert exit_status(["harvest"]) == 0;
    assert exit_status(["fits", "2"]) == 0;
    assert exit_status(["affected", "basil"]) == 0;
    assert exit_status(["pairs", "tomato"]) == 0;
    assert exit_status(["plants"]) == 0;
}

test "a wrong name exits 1 and changes nothing" {
    in_test_dir();
    assert exit_status(["add-bed", "1", "2"]) == 0;
    before = open("plotkeeper.json").read();
    assert exit_status(["plant", "kale", "1"]) == 1;
    assert exit_status(["plant", "tomato", "bed 9"]) == 1;
    assert exit_status(["remove-bed", "nowhere"]) == 1;
    assert exit_status(["affected", "dragonfruit"]) == 1;
    assert exit_status(["fits", "7"]) == 1;
    assert open("plotkeeper.json").read() == before;
}

test "a change the garden refuses exits 1" {
    in_test_dir();
    assert exit_status(["add-bed", "1", "2"]) == 0;
    assert exit_status(["plant", "tomato", "1"]) == 0;
    assert exit_status(["plant", "fennel", "1"]) == 1;
    assert exit_status(["plant", "fennel", "1", "--force"]) == 0;
    assert exit_status(["plant", "basil", "1"]) == 1;
    assert exit_status(["add-bed", "1", "3"]) == 1;
}

test "a wrong command line exits 2" {
    in_test_dir();
    assert exit_status([]) == 2;
    assert exit_status(["grow"]) == 2;
    assert exit_status(["add-bed", "1"]) == 2;
    assert exit_status(["add-bed", "1", "none"]) == 2;
    assert exit_status(["plant", "tomato", "1", "-n", "0"]) == 2;
    assert exit_status(["water", "--date", "yesterday"]) == 2;
    assert exit_status(["add-pair", "a", "loves", "b"]) == 2;
    assert not os.path.exists("plotkeeper.json");
}

test "help exits 0 for the program and for every command" {
    in_test_dir();
    assert exit_status(["--help"]) == 0;
    for cmd in [
        "beds",
        "add-bed",
        "remove-bed",
        "resize-bed",
        "plants",
        "add-plant",
        "pairs",
        "add-pair",
        "plant",
        "unplant",
        "watered",
        "water",
        "harvest",
        "fits",
        "affected",
        "chat",
    ] {
        assert exit_status([cmd, "--help"]) == 0, cmd;
    }
}

test "new plants and pairs are kept between runs" {
    in_test_dir();
    assert exit_status(["add-plant", "kale", "--water", "3", "--harvest", "55"]) == 0;
    assert exit_status(["add-pair", "kale", "harms", "basil", "--both"]) == 0;
    assert exit_status(["add-bed", "1", "5"]) == 0;
    assert exit_status(["plant", "kale", "1"]) == 0;
    assert exit_status(["plant", "basil", "1"]) == 1;
    load_garden();
    assert harms(find_plant("basil"), find_plant("kale"));
}
