def fresh(name: str) -> str {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], name);
    if os.path.exists(path) {
        os.remove(path);
    }
    return path;
}

def kept(path: str) -> str {
    with open(path) as f {
        return f.read();
    }
}

test "help explains the program and every command" {
    path = fresh("help.json");
    assert run_cli(["--help"], path) == 0;
    for cmd in [
        "beds",
        "add-bed",
        "remove-bed",
        "plants",
        "add-plant",
        "pairs",
        "relate",
        "plant",
        "remove",
        "water",
        "watered",
        "harvest",
        "fits",
        "affected",
        "chat",
    ] {
        assert run_cli([cmd, "--help"], path) == 0, f"{cmd} --help";
    }
    assert not os.path.exists(path), "help writes no garden";
}

test "a wrong command line is status 2" {
    path = fresh("usage.json");
    assert run_cli([], path) == 2;
    assert run_cli(["frobnicate"], path) == 2;
    assert run_cli(["plant", "tomato"], path) == 2;
    assert run_cli(["add-bed", "1"], path) == 2;
    assert run_cli(["add-bed", "1", "--room", "zero"], path) == 2;
    assert run_cli(["add-bed", "1", "--room", "0"], path) == 2;
    assert run_cli(["plant", "tomato", "1", "--on", "2026-13-01"], path) == 2;
    assert run_cli(["relate", "basil", "loves", "tomato"], path) == 2;
}

test "a wrong name is status 1" {
    path = fresh("names.json");
    assert run_cli(["add-bed", "1", "--room", "4"], path) == 0;
    assert run_cli(["plant", "tomato", "9"], path) == 1;
    assert run_cli(["plant", "triffid", "1"], path) == 1;
    assert run_cli(["fits", "9"], path) == 1;
    assert run_cli(["affected", "basil"], path) == 1;
    assert run_cli(["remove", "tomato", "1"], path) == 1;
    assert run_cli(["add-bed", "1", "--room", "4"], path) == 1;
    assert run_cli(["watered", "9"], path) == 1;
}

test "a refused change is status 3 and changes nothing" {
    path = fresh("refused.json");
    assert run_cli(["add-bed", "1", "--room", "2"], path) == 0;
    assert run_cli(["plant", "tomato", "1"], path) == 0;
    before = kept(path);
    assert run_cli(["plant", "fennel", "1"], path) == 3;
    assert run_cli(["plant", "basil", "1", "-n", "2"], path) == 3;
    assert kept(path) == before;
    assert run_cli(["plant", "fennel", "1", "--anyway"], path) == 0;
    assert "fennel" in kept(path);
}

test "the garden is kept between runs" {
    path = fresh("kept.json");
    assert run_cli(["add-bed", "2", "--room", "6"], path) == 0;
    assert run_cli(["plant", "tomatoes", "bed 2", "--count", "3", "--on", "2026-05-01"], path) == 0;
    assert run_cli(["add-plant", "pepper", "--water", "2", "--harvest", "70"], path) == 0;
    assert run_cli(["relate", "basil", "helps", "pepper"], path) == 0;
    assert run_cli(["watered", "2", "--on", "2026-05-03"], path) == 0;
    text = kept(path);
    assert '"plant": "tomato"' in text and '"count": 3' in text;
    assert '"watered": "2026-05-03"' in text;
    assert '"pepper"' in text;
    for cmd in [
        ["beds"],
        ["plants"],
        ["pairs"],
        ["water", "--today", "2026-05-06"],
        ["harvest", "--today", "2026-08-01"],
        ["fits", "2"],
        ["affected", "tomato"],
    ] {
        assert run_cli(cmd, path) == 0, " ".join(cmd);
    }
    assert kept(path) == text, "reads change nothing";
    assert run_cli(["remove", "tomato", "2", "-n", "1"], path) == 0;
    assert '"count": 2' in kept(path);
    assert run_cli(["remove-bed", "2"], path) == 0;
    assert '"beds": []' in kept(path);
}

test "chat without a key says so and asks no model" {
    path = fresh("chat.json");
    os.environ.pop("OPENAI_API_KEY", None);
    assert run_cli(["chat"], path) == 3;
}
