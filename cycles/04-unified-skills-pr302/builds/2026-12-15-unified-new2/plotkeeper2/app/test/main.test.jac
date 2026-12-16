import os;
import json;

def into(tag: str) {
    folder = os.path.join(os.environ.get("NEOJAC_TEST_DIR", "."), "main-" + tag);
    os.makedirs(folder, exist_ok=True);
    os.chdir(folder);
    if os.path.exists("plotkeeper.json") {
        os.remove("plotkeeper.json");
    }
}

def kept -> dict[str, any] {
    with open("plotkeeper.json") as f {
        return json.load(f);
    }
}

test "the garden is kept in the current folder between runs" {
    into("keep");
    assert run(["beds"]) == 0;
    assert not os.path.exists("plotkeeper.json"), "reading changes nothing";
    assert run(["add-bed", "bed 2", "6"]) == 0;
    assert run(["plant", "tomatoes", "2", "-n", "3", "--date", "2026-05-01"]) == 0;
    assert run(["plant", "basil", "bed 2"]) == 0;
    beds_kept: list[any] = kept()["beds"];
    assert len(beds_kept) == 1 and len(beds_kept[0]["plantings"]) == 2;
    assert run(["unplant", "tomato", "bed 2", "-n", "1"]) == 0;
    assert run(["watered", "bed 2", "--date", "2026-05-03"]) == 0;
    held: list[any] = kept()["beds"][0]["plantings"];
    assert [(str(p["plant"]), int(p["count"]), str(p["watered"])) for p in held] == [
        ("basil", 1, "2026-05-03"),
        ("tomato", 2, "2026-05-03"),
    ];
}

test "exit 1 for a wrong name or a refused change" {
    into("names");
    assert run(["add-bed", "bed 1", "2"]) == 0;
    assert run(["plant", "kale", "bed 1"]) == 1;
    assert run(["plant", "tomato", "bed 9"]) == 1;
    assert run(["remove-bed", "bed 9"]) == 1;
    assert run(["relations", "kale"]) == 1;
    assert run(["affected", "kale"]) == 1;
    assert run(["fits", "bed 9"]) == 1;
    assert run(["plant", "tomato", "bed 1"]) == 0;
    assert run(["plant", "potato", "bed 1"]) == 1, "harms the tomato";
    assert run(["plant", "basil", "bed 1", "-n", "5"]) == 1, "no room";
    assert run(["plant", "potato", "bed 1", "--anyway"]) == 0;
}

test "exit 2 for a wrong command line" {
    into("usage");
    assert run([]) == 2;
    assert run(["frob"]) == 2;
    assert run(["plant", "tomato"]) == 2;
    assert run(["plant", "tomato", "bed 1", "-n", "three"]) == 2;
    assert run(["add-bed", "bed 1"]) == 2;
    assert run(["relate", "basil", "likes", "tomato"]) == 2;
    assert run(["water", "--date", "2026-02-30"]) == 2;
    assert run(["beds", "--colour"]) == 2;
    assert not os.path.exists("plotkeeper.json");
}

test "help explains the program and every command" {
    into("help");
    assert run(["--help"]) == 0;
    for command in [
        "beds",
        "add-bed",
        "remove-bed",
        "plants",
        "add-plant",
        "relations",
        "relate",
        "plant",
        "unplant",
        "watered",
        "water",
        "harvest",
        "fits",
        "companions",
        "affected",
        "chat",
    ] {
        assert run([command, "--help"]) == 0, command;
    }
}

test "the questions answer from the command line" {
    into("questions");
    assert run(["add-bed", "bed 1", "8"]) == 0;
    assert run(["plant", "onion", "1", "--date", "2026-01-01"]) == 0;
    assert run(["plant", "carrot", "1", "--date", "2026-01-01"]) == 0;
    for argv in [
        ["water"],
        ["water", "--date", "2026-01-02"],
        ["harvest", "--date", "2026-12-01"],
        ["fits", "bed 1"],
        ["companions", "basil"],
        ["affected", "onion"],
        ["affected", "onion", "--bed", "bed 1"],
        ["plants"],
        ["relations"],
    ] {
        assert run(argv) == 0, " ".join(argv);
    }
    assert run(["add-plant", "kale", "--water-every", "3", "--harvest-days", "60"]) == 0;
    assert run(["relate", "kale", "helps", "onion"]) == 0;
    assert run(["relations", "kale"]) == 0;
}
