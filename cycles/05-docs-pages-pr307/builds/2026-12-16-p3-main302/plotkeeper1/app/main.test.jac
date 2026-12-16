import json;
import os;

test "the plain commands keep the garden between runs" {
    folder = os.path.join(os.environ["NEOJAC_TEST_DIR"], "kept");
    os.makedirs(folder, exist_ok=True);
    os.chdir(folder);
    if os.path.exists("plotkeeper.json") {
        os.remove("plotkeeper.json");
    }
    assert main(["beds"]) == 0;
    assert not os.path.exists("plotkeeper.json");
    assert main(["add-bed", "bed 2", "4"]) == 0;
    assert main(["plant", "2", "tomatoes", "3", "--on", "2026-05-01"]) == 0;
    assert main(["watered", "1", "--on", "2026-05-02"]) == 0;
    with open("plotkeeper.json") as f {
        text = f.read();
    }
    assert '"bed": "bed 2"' in text;
    assert '"watered": "2026-05-02"' in text;
    assert main(["--today", "2026-05-04", "water"]) == 0;
    assert main(["fits", "bed 2"]) == 0;
    assert main(["affected", "tomato"]) == 0;
}

test "a wrong name is exit status 1" {
    folder = os.path.join(os.environ["NEOJAC_TEST_DIR"], "wrong-name");
    os.makedirs(folder, exist_ok=True);
    os.chdir(folder);
    if os.path.exists("plotkeeper.json") {
        os.remove("plotkeeper.json");
    }
    assert main(["add-bed", "north", "2"]) == 0;
    assert main(["plant", "south", "tomato"]) == 1;
    assert main(["plant", "north", "okra"]) == 1;
    assert main(["unplant", "9"]) == 1;
    assert main(["fits", "south"]) == 1;
    assert main(["affected", "okra"]) == 1;
    assert main(["pairs", "okra"]) == 1;
}

test "a refused change is exit status 1 and changes nothing" {
    folder = os.path.join(os.environ["NEOJAC_TEST_DIR"], "refused");
    os.makedirs(folder, exist_ok=True);
    os.chdir(folder);
    if os.path.exists("plotkeeper.json") {
        os.remove("plotkeeper.json");
    }
    assert main(["add-bed", "north", "3"]) == 0;
    assert main(["plant", "north", "tomato", "2"]) == 0;
    assert main(["plant", "north", "fennel"]) == 1;
    assert main(["plant", "north", "basil", "2"]) == 1;
    assert main(["add-bed", "North", "3"]) == 1;
    with open("plotkeeper.json") as f {
        data: dict[str, any] = json.load(f);
    }
    assert [str(p["plant"]) for p in data["plantings"]] == ["tomato"];
    assert main(["plant", "north", "fennel", "--force"]) == 0;
}

test "a wrong command line is exit status 2" {
    folder = os.path.join(os.environ["NEOJAC_TEST_DIR"], "wrong-line");
    os.makedirs(folder, exist_ok=True);
    os.chdir(folder);
    for argv in [
        [],
        ["frobnicate"],
        ["add-bed", "north"],
        ["add-bed", "north", "many"],
        ["plant", "north", "tomato", "0"],
        ["plant", "north", "tomato", "--on", "May"],
        ["--today", "soon", "water"],
        ["add-pair", "basil", "loves", "tomato"],
        ["watered"],
    ] {
        try {
            main(argv);
            assert False, f"{argv} was taken";
        } except SystemExit as e {
            assert e.code == 2, f"{argv} gave {e.code}";
        }
    }
}

test "--help explains the program and each command" {
    parser = build_parser();
    text = parser.format_help();
    for word in ["beds", "plant", "water", "harvest", "fits", "affected", "chat", "Exit status"] {
        assert word in text, word;
    }
    for argv in [["--help"], ["plant", "--help"], ["chat", "--help"]] {
        try {
            main(argv);
            assert False, f"{argv} did not stop";
        } except SystemExit as e {
            assert e.code == 0;
        }
    }
}
