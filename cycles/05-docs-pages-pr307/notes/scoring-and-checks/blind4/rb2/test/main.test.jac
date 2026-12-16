import shutil;
import from stdjac { By, ByCall }

glob PNG_START: bytes = b"\x89PNG\r\n\x1a\n";

obj Replies(By) {
    has replies: list[dict[str, any]] = [],
        failure: str = "",
        asked: int = 0;

    def invoke(call: ByCall) -> any;
}

impl Replies.invoke(call: ByCall) -> any {
    self.asked += 1;
    if self.failure {
        raise ByError(self.failure);
    }
    return call.decode(self.replies[(self.asked - 1) % len(self.replies)]);
}

def fresh_folder(name: str);
def photo(name: str) -> str;
def receipt_reply(
    shop: str, day: str, lines: list[tuple[str, float, float, str]]
) -> dict[str, any];
def two_receipts -> Replies;
def kept -> dict[str, any];

impl fresh_folder(name: str) {
    folder = os.path.join(os.environ["NEOJAC_TEST_DIR"], name);
    if os.path.exists(folder) {
        shutil.rmtree(folder);
    }
    os.makedirs(folder);
    os.chdir(folder);
    os.environ["OPENAI_API_KEY"] = "test-key";
    for var in ["JAC_LLM_ADDRESS", "JAC_LLM_MODEL", "JAC_LLM_KEY"] {
        if var in os.environ {
            del os.environ[var];
        }
    }
}

impl photo(name: str) -> str {
    with open(name, "wb") as f {
        f.write(PNG_START + name.encode());
    }
    return name;
}

impl receipt_reply(
    shop: str, day: str, lines: list[tuple[str, float, float, str]]
) -> dict[str, any] {
    return {
        "is_receipt": True,
        "shop": shop,
        "date": day,
        "lines": [
            {"thing": t, "quantity": q, "unit_price": p, "total": round(q * p, 2), "category": c}
            for (t, q, p, c) in lines
        ],
    };
}

impl two_receipts -> Replies {
    return Replies(
        replies=[
            receipt_reply(
                "GREENLEAF MARKET",
                "2026-05-03",
                [("Milk 1L", 2.0, 1.19, "DRINK"), ("Bread", 1.0, 2.40, "FOOD")],
            ),
            receipt_reply(
                "CORNER STORE 24",
                "2026-05-11",
                [("Milk 1L", 1.0, 1.45, "DRINK"), ("Paper towels", 1.0, 4.20, "HOUSEHOLD")],
            ),
        ],
    );
}

impl kept -> dict[str, any] {
    with open(DATA_FILE) as f {
        return json.load(f);
    }
}

test "--help and COMMAND --help explain themselves" {
    fresh_folder("help");
    assert run(["--help"]) == OK;
    for command in ["add", "ask", "shops", "receipts", "spent", "where", "delete"] {
        assert run([command, "--help"]) == OK, command;
    }
    assert make_parser().format_help().count("Exit status") == 1;
}

test "a wrong command line ends with status 2" {
    fresh_folder("usage");
    for argv in [
        [],
        ["bogus"],
        ["add"],
        ["where"],
        ["delete"],
        ["spent", "--month", "May"],
        ["spent", "--month", "2026-13"],
        ["spent", "--by", "day"],
        ["shops", "extra"],
    ] {
        assert run(argv) == WRONG_COMMAND, argv;
    }
}

test "photos read by the model are kept between runs, in the current folder" {
    fresh_folder("add");
    model = two_receipts();
    reader = model;
    assert run(["add", photo("greenleaf.png"), photo("corner.png")]) == OK;
    assert model.asked == 2;
    data = kept();
    assert [(r["number"], r["shop"], r["date"]) for r in data["receipts"]] == [
        (1, "GREENLEAF MARKET", "2026-05-03"),
        (2, "CORNER STORE 24", "2026-05-11"),
    ];
    assert sorted([(t["name"], t["category"]) for t in data["things"]]) == [
        ("Bread", "food"),
        ("Milk 1L", "drink"),
        ("Paper towels", "household"),
    ];
    assert data["receipts"][0]["lines"][0] == {
        "thing": "Milk 1L",
        "quantity": 2.0,
        "unit_cents": 119,
        "total_cents": 238,
    };
    for command in [
        ["shops"],
        ["receipts"],
        ["receipts", "#2"],
        ["spent"],
        ["spent", "--by", "category"],
    ] {
        assert run(command) == OK, " ".join(command);
    }
    assert run(["spent", "--month", "2026-05", "--by", "shop"]) == OK;
    assert [(r.number, r.total) for r in all_receipts()] == [(1, 4.78), (2, 5.65)];
    assert run(["where", "milk"]) == OK;
    assert run(["where", "paper", "towels"]) == OK;
}

test "a wrong name or file ends with status 1" {
    fresh_folder("names");
    reader = two_receipts();
    assert run(["add", photo("greenleaf.png")]) == OK;
    assert run(["where", "caviar"]) == WRONG_NAME;
    assert run(["receipts", "9"]) == WRONG_NAME;
    assert run(["delete", "9"]) == WRONG_NAME;
    assert run(["delete", "first"]) == WRONG_NAME;
    assert run(["add", "missing.png"]) == WRONG_NAME;
    with open(DATA_FILE, "w") as f {
        f.write("not json");
    }
    assert run(["shops"]) == WRONG_NAME;
}

test "a photo that is not PNG or JPEG, or over 2 MB, is refused before the model is asked" {
    fresh_folder("refused");
    model = two_receipts();
    reader = model;
    with open("note.png", "w") as f {
        f.write("not a picture");
    }
    with open("big.png", "wb") as big {
        big.write(PNG_START + b"\x00" * (2 * 1024 * 1024));
    }
    assert run(["add", photo("greenleaf.png"), "note.png"]) == WRONG_NAME;
    assert run(["add", "big.png"]) == WRONG_NAME;
    assert model.asked == 0;
    assert not os.path.exists(DATA_FILE);
}

test "delete takes a receipt with its lines, and the shop and things no other receipt mentions" {
    fresh_folder("delete");
    reader = two_receipts();
    assert run(["add", photo("greenleaf.png"), photo("corner.png")]) == OK;
    assert run(["delete", "2"]) == OK;
    data = kept();
    assert [r["number"] for r in data["receipts"]] == [1];
    assert sorted([t["name"] for t in data["things"]]) == ["Bread", "Milk 1L"];
    assert run(["delete", "2"]) == WRONG_NAME;
    assert run(["where", "towels"]) == WRONG_NAME;
    assert run(["delete", "#1"]) == OK;
    assert kept()["receipts"] == [] and kept()["things"] == [];
    assert run(["add", photo("again.png")]) == OK;
    assert [r["number"] for r in kept()["receipts"]] == [3];
}

test "with no key the model is not asked, and the status is 3" {
    fresh_folder("nokey");
    model = two_receipts();
    reader = model;
    del os.environ["OPENAI_API_KEY"];
    assert run(["add", photo("greenleaf.png")]) == NO_MODEL;
    assert run(["ask"]) == NO_MODEL;
    assert model.asked == 0;
}

test "a local server set in receiptbox.ini needs no key" {
    fresh_folder("local");
    del os.environ["OPENAI_API_KEY"];
    with open(SETTINGS_FILE, "w") as f {
        f.write("[model]\naddress = http://localhost:11434/v1\n");
    }
    reader = two_receipts();
    assert run(["add", photo("greenleaf.png")]) == OK;
    assert os.environ["JAC_LLM_ADDRESS"] == "http://localhost:11434/v1";
    settings = model_settings();
    assert settings.name == "" and settings.address == "http://localhost:11434/v1";
}

test "the model named in receiptbox.ini is used, and the environment wins over it" {
    fresh_folder("settings");
    with open(SETTINGS_FILE, "w") as f {
        f.write("[model]\nname = gpt-5.4-nano\n");
    }
    assert model_settings().name == "gpt-5.4-nano";
    os.environ["JAC_LLM_MODEL"] = "gpt-5.5";
    assert model_settings().name == "gpt-5.5";
}

test "a model that cannot be used ends with status 3, and keeps what it read before" {
    fresh_folder("failing");
    reader = Replies(
        failure="the model's API can't be reached: <urlopen error [Errno 61] Connection refused>"
    );
    assert run(["add", photo("greenleaf.png")]) == NO_MODEL;
    assert not os.path.exists(DATA_FILE);
    reader = Replies(
        replies=[{"is_receipt": True, "shop": "X", "date": "2026-05-03", "lines": "none"}]
    );
    assert run(["add", photo("greenleaf.png")]) == NO_MODEL;
    reader = two_receipts();
    assert run(["add", photo("greenleaf.png")]) == OK;
    reader = Replies(
        failure="the model's API answered 401: {\"error\": {\"message\": \"Incorrect API key "
            "provided\"}}",
    );
    assert run(["add", photo("corner.png")]) == NO_MODEL;
    assert [r["number"] for r in kept()["receipts"]] == [1];
}

test "each way the model fails is said in one line" {
    cases = [
        (
            ByError(
                "the model's API answered 401: {\n"
                "  \"error\": {\n"
                "    \"message\": \"Incorrect API key provided: sk-x.\"\n"
                "  }\n"
                "}",
            ),
            "wrong key",
        ),
        (
            ByError(
                "the model's API can't be reached: <urlopen error [Errno 8] nodename nor servname "
                "provided>",
            ),
            "no network",
        ),
        (ByError("the model's API can't be reached: timed out"), "no network"),
        (
            ByError(
                "read_receipt: the model's reply doesn't fit its result (.lines: expected a list): "
                "{}",
            ),
            "does not fit",
        ),
        (CodecError(".lines: expected a list, got 'none'"), "does not fit"),
        (ByError("ANTHROPIC_API_KEY isn't set"), "no key"),
        (
            ByError(
                "the model's API answered 404: {\"error\": {\"message\": \"The model `x` does not "
                "exist\"}}",
            ),
            "does not exist",
        ),
    ];
    for (error, said) in cases {
        line = model_problem(error);
        assert said in line, line;
        assert "\n" not in line, line;
    }
    assert "Incorrect API key provided" in model_problem(cases[0][0]);
}
