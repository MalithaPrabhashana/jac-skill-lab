import os;
import json;
import shutil;

def folder(name: str) -> str {
    made = os.path.join(os.environ["NEOJAC_TEST_DIR"], name);
    shutil.rmtree(made, ignore_errors=True);
    os.makedirs(made);
    return made;
}

def saved_garden(at: str) -> dict[str, any] {
    with open(garden_path(at), encoding="utf-8") as f {
        data: dict[str, any] = json.load(f);
    }
    return data;
}

test "help is status 0, for the program and for each command" {
    at = folder("help");
    assert run(["--help"], at) == 0;
    for c in ["beds", "plant", "water", "harvest", "fits", "affected", "chat", "add-pair"] {
        assert run([c, "--help"], at) == 0, c;
    }
    assert not os.path.exists(garden_path(at));
}

test "a wrong command line is status 2" {
    at = folder("usage");
    for argv in [
        [],
        ["frob"],
        ["plant"],
        ["plant", "bed 1", "tomato", "0"],
        ["plant", "bed 1", "tomato", "many"],
        ["add-bed", "bed 1"],
        ["water", "--today", "soon"],
        ["add-pair", "basil", "loves", "tomato"],
        ["beds", "extra"],
    ] {
        assert run(argv, at) == 2, str(argv);
    }
}

test "a wrong name is status 1 and changes nothing" {
    at = folder("names");
    assert run(["add-bed", "bed 1", "4"], at) == 0;
    before = saved_garden(at);
    for argv in [
        ["plant", "bed 9", "tomato"],
        ["plant", "bed 1", "kale"],
        ["fits", "bed 9"],
        ["affected", "kale"],
        ["unplant", "bed 1", "tomato"],
        ["watered", "bed 9"],
        ["remove-bed", "bed 9"],
        ["add-pair", "kale", "helps", "basil"],
        ["bed", "nowhere"],
    ] {
        assert run(argv, at) == 1, str(argv);
    }
    assert saved_garden(at) == before;
}

test "reading commands work on a new garden and write nothing" {
    at = folder("reads");
    for argv in [["beds"], ["plants"], ["pairs"], ["pairs", "basil"], ["water"], ["harvest"]] {
        assert run(argv, at) == 0, str(argv);
    }
    assert not os.path.exists(garden_path(at));
}

test "the garden is kept between runs in the folder" {
    at = folder("kept");
    assert run(["add-bed", "bed 2", "5"], at) == 0;
    assert run(["plant", "bed 2", "tomatoes", "3", "--on", "2026-05-01"], at) == 0;
    assert run(["add-plant", "kale", "3", "55"], at) == 0;
    assert run(["add-pair", "kale", "helps", "tomato"], at) == 0;
    data = saved_garden(at);
    beds: list[any] = data["beds"];
    assert len(beds) == 1 and beds[0]["name"] == "bed 2";
    held: list[any] = beds[0]["plantings"];
    assert held[0]["plant"] == "tomato"
        and held[0]["count"] == 3
        and held[0]["planted"] == "2026-05-01";
    pairs: list[any] = data["pairs"];
    assert {"plant": "kale", "relation": "helps", "other": "tomato"} in pairs;
}

test "planting next to a harmful plant needs --anyway" {
    at = folder("harm");
    run(["add-bed", "bed 1", "6"], at);
    assert run(["plant", "bed 1", "tomato", "2"], at) == 0;
    assert run(["plant", "bed 1", "potato"], at) == 1;
    assert len(saved_garden(at)["beds"][0]["plantings"]) == 1;
    assert run(["plant", "bed 1", "potato", "--anyway"], at) == 0;
    assert len(saved_garden(at)["beds"][0]["plantings"]) == 2;
}

test "a full bed refuses more" {
    at = folder("full");
    run(["add-bed", "small", "2"], at);
    assert run(["plant", "small", "lettuce", "2"], at) == 0;
    assert run(["plant", "small", "lettuce"], at) == 1;
    assert run(["resize-bed", "small", "1"], at) == 1;
    assert run(["resize-bed", "small", "3"], at) == 0;
    assert run(["plant", "small", "lettuce"], at) == 0;
}

test "watering, harvest and the questions answer with status 0" {
    at = folder("questions");
    run(["add-bed", "bed 1", "8"], at);
    run(["plant", "bed 1", "marigold", "--on", "2026-05-01"], at);
    run(["plant", "bed 1", "bean", "2", "--on", "2026-05-01"], at);
    for argv in [
        ["water", "--today", "2026-05-04"],
        ["watered", "bed 1", "--on", "2026-05-04"],
        ["watered", "bed 1", "bean"],
        ["harvest", "--today", "2026-07-01"],
        ["fits", "bed 1"],
        ["affected", "marigold"],
        ["affected", "marigold", "--bed", "bed 1"],
        ["unplant", "bed 1", "bean", "1"],
        ["remove-bed", "bed 1"],
    ] {
        assert run(argv, at) == 0, str(argv);
    }
    assert saved_garden(at)["beds"] == [];
}

test "chat without a key is refused before any model is asked" {
    at = folder("chat");
    if os.environ.get("OPENAI_API_KEY", "")
        or os.environ.get("JAC_LLM_KEY", "")
        or os.environ.get("JAC_LLM_ADDRESS", "")
    {
        return;
    }
    assert run(["chat"], at) == 1;
}
