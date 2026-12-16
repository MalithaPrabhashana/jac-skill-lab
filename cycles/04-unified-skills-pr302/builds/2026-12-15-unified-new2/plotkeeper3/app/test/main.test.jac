import os;
import json;

def in_fresh_folder(name: str) {
    folder = os.path.join(os.environ["NEOJAC_TEST_DIR"], name);
    os.makedirs(folder, exist_ok=True);
    file = os.path.join(folder, "plotkeeper.json");
    if os.path.exists(file) {
        os.remove(file);
    }
    os.chdir(folder);
}

test "help explains itself and exits 0" {
    in_fresh_folder("help");
    assert run(["--help"]) == 0;
    assert run(["plant", "--help"]) == 0;
    assert run(["affected", "--help"]) == 0;
    assert run(["chat", "--help"]) == 0;
}

test "a wrong command line exits 2" {
    in_fresh_folder("usage");
    assert run([]) == 2;
    assert run(["dig"]) == 2;
    assert run(["add-bed", "b"]) == 2;
    assert run(["add-bed", "b", "many"]) == 2;
    assert run(["add-bed", "b", "0"]) == 2;
    assert run(["plant", "tomato", "b", "--on", "2026-13-01"]) == 2;
    assert run(["--today", "soon", "water"]) == 2;
    assert run(["add-pair", "basil", "likes", "tomato"]) == 2;
}

test "a wrong name exits 1" {
    in_fresh_folder("names");
    assert run(["add-bed", "bed 1", "4"]) == 0;
    assert run(["plant", "tomato", "bed 9"]) == 1;
    assert run(["plant", "kale", "bed 1"]) == 1;
    assert run(["fits", "bed 9"]) == 1;
    assert run(["affected", "kale"]) == 1;
    assert run(["remove", "tomato", "bed 1"]) == 1;
}

test "the garden is kept between runs in the current folder" {
    in_fresh_folder("kept");
    assert run(["add-bed", "bed 2", "6"]) == 0;
    assert run(["plant", "tomatoes", "2", "-n", "3", "--today", "2026-05-01"]) == 0;
    assert run(["plant", "potato", "2"]) == 1;
    assert run(["plant", "basil", "2"]) == 0;
    with open("plotkeeper.json") as f {
        data = json.loads(f.read());
    }
    rows = data["beds"][0]["plantings"];
    assert len(rows) == 2;
    assert str(rows[0]["plant"]) == "tomato" and int(rows[0]["count"]) == 3;
    assert str(rows[0]["planted"]) == "2026-05-01";
}

test "the read commands work without the assistant" {
    in_fresh_folder("reads");
    assert run(["add-bed", "b", "6"]) == 0;
    assert run(["plant", "corn", "b", "--on", "2026-01-01"]) == 0;
    for args in [
        ["beds"],
        ["plants"],
        ["pairs"],
        ["pairs", "corn"],
        ["plantings"],
        ["plantings", "b"],
        ["water"],
        ["harvest"],
        ["fits", "b"],
        ["companions", "basil"],
        ["affected", "corn"],
        ["affected", "corn", "--bed", "b"],
    ] {
        assert run(args) == 0, f"{args}";
    }
    assert run(["watered", "b", "corn"]) == 0;
    assert run(["remove", "corn", "b"]) == 0;
    assert run(["remove-bed", "b"]) == 0;
}
