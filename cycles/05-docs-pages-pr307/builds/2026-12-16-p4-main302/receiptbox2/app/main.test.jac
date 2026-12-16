import shutil;
import from stdjac { By, ByCall, ByError }

glob asked: list[str] = [];

obj Fixed(By) {
    has answers: dict[str, dict[str, any]] = {},
        fails: str = "";

    def invoke(call: ByCall) -> any {
        f = call.files["file-1"];
        asked.append(f.ctype);
        if self.fails != "" {
            raise ByError(self.fails);
        }
        return call.decode(self.answers[str(f.size)]);
    }
}

def sample(name: str) -> str {
    at = os.path.abspath(os.getcwd());
    while True {
        path = os.path.join(at, "samples", name);
        if os.path.exists(path) {
            return path;
        }
        up = os.path.dirname(at);
        if up == at {
            raise FileNotFoundError(name);
        }
        at = up;
    }
}

def workdir(name: str) -> str {
    path = os.path.join(os.environ.get("NEOJAC_TEST_DIR", "."), name);
    if os.path.exists(path) {
        shutil.rmtree(path);
    }
    os.makedirs(path);
    return path;
}

def item(thing: str, qty: int, unit: float, total: float, category: str) -> dict[str, any] {
    return {"thing": thing, "qty": qty, "unit_price": unit, "total": total, "category": category};
}

def model_of_samples -> Fixed {
    answers: dict[str, dict[str, any]] = {};
    answers[str(os.path.getsize(sample("cornerstore-2026-05-11.png")))] = {
        "shop": "Corner Store 24",
        "date": "2026-05-11",
        "lines": [
            item("Milk 1L", 1, 1.45, 1.45, "FOOD"),
            item("Cola 2L", 2, 1.89, 3.78, "DRINK"),
            item("Paper towels", 1, 4.20, 4.20, "HOUSEHOLD"),
        ],
    };
    answers[str(os.path.getsize(sample("greenleaf-2026-05-03.png")))] = {
        "shop": "Greenleaf Market",
        "date": "2026-05-03",
        "lines": [
            item("Milk 1L", 2, 1.19, 2.38, "FOOD"),
            item("Bread", 1, 2.40, 2.40, "FOOD"),
            item("Apples 1kg", 1, 3.10, 3.10, "FOOD"),
            item("Dish soap", 1, 2.75, 2.75, "HOUSEHOLD"),
            item("Orange juice", 1, 2.99, 2.99, "DRINK"),
        ],
    };
    answers[str(os.path.getsize(sample("greenleaf-2026-06-01.png")))] = {
        "shop": "Greenleaf Market",
        "date": "2026-06-01",
        "lines": [
            item("Milk 1L", 3, 1.09, 3.27, "FOOD"),
            item("Coffee beans", 1, 8.50, 8.50, "FOOD"),
            item("Bananas", 6, 0.25, 1.50, "FOOD"),
            item("Laundry liquid", 1, 6.99, 6.99, "HOUSEHOLD"),
        ],
    };
    return Fixed(answers=answers);
}

def with_key {
    os.environ.pop("JAC_LLM_ADDRESS", None);
    os.environ["OPENAI_API_KEY"] = "sk-test";
}

def all_samples -> list[str] {
    return [
        sample("greenleaf-2026-05-03.png"),
        sample("cornerstore-2026-05-11.png"),
        sample("greenleaf-2026-06-01.png"),
    ];
}

def kept(folder: str) -> Store {
    return open_store(os.path.join(folder, DB_NAME));
}

test "add reads every photo and keeps what the model read" {
    with_key();
    use_answerer(model_of_samples());
    d = workdir("add");
    assert run(["add"] + all_samples(), d) == 0;
    assert asked == ["image/png", "image/png", "image/png"];
    s = kept(d);
    assert [(r.shop, r.date, r.lines, r.total) for r in s.receipts()] == [
        ("Greenleaf Market", "2026-05-03", 5, 1362),
        ("Corner Store 24", "2026-05-11", 3, 943),
        ("Greenleaf Market", "2026-06-01", 4, 2026),
    ];
    assert [(t.key, t.spent) for t in s.spent("", "category")] == [
        ("food", 2260),
        ("household", 1394),
        ("drink", 677),
    ];
}

test "what add kept is there for the next run" {
    with_key();
    use_answerer(model_of_samples());
    d = workdir("again");
    assert run(["add", sample("cornerstore-2026-05-11.png")], d) == 0;
    assert run(["receipts"], d) == 0;
    assert run(["shops"], d) == 0;
    assert run(["spent", "--month", "2026-05", "--by", "shop"], d) == 0;
    assert run(["where", "milk"], d) == 0;
    assert kept(d).spent()[0].spent == 943;
}

test "a bad photo is refused with nothing sent to the model" {
    with_key();
    use_answerer(model_of_samples());
    d = workdir("bad");
    text = os.path.join(d, "notes.png");
    with open(text, "w") as f {
        f.write("not a picture");
    }
    big = os.path.join(d, "big.jpg");
    with open(big, "wb") as g {
        g.write(b"\xff\xd8\xff" + b"\x00" * (2 * 1024 * 1024));
    }
    assert run(["add", sample("cornerstore-2026-05-11.png"), text], d) == 1;
    assert run(["add", big], d) == 1;
    assert run(["add", os.path.join(d, "missing.png")], d) == 1;
    assert asked == [];
    assert kept(d).receipts() == [];
}

test "a photo kept already is refused" {
    with_key();
    use_answerer(model_of_samples());
    d = workdir("twice");
    corner = sample("cornerstore-2026-05-11.png");
    assert run(["add", corner], d) == 0;
    assert run(["add", corner], d) == 1;
    assert run(["add", sample("greenleaf-2026-05-03.png"), sample("greenleaf-2026-05-03.png")], d)
        == 1;
    assert len(asked) == 1;
    assert len(kept(d).receipts()) == 1;
}

test "with no key the model is not asked and the status is 3" {
    os.environ.pop("OPENAI_API_KEY", None);
    os.environ.pop("JAC_LLM_ADDRESS", None);
    os.environ.pop("JAC_LLM_KEY", None);
    use_answerer(model_of_samples());
    d = workdir("nokey");
    assert run(["add", sample("cornerstore-2026-05-11.png")], d) == 3;
    assert run(["ask"], d) == 3;
    assert asked == [];
}

test "a model that cannot be used ends add with status 3" {
    with_key();
    d = workdir("down");
    for message in [
        "the model's API can't be reached: <urlopen error [Errno 8] nodename nor servname provided>",
        "the model's API answered 401: {\"error\": {\"message\": \"Incorrect API key provided.\"}}",
        "read_receipt: the model's reply doesn't fit its result",
    ] {
        use_answerer(Fixed(fails=message));
        assert run(["add", sample("cornerstore-2026-05-11.png")], d) == 3;
    }
    assert kept(d).receipts() == [];
}

test "a wrong name is status 1" {
    with_key();
    use_answerer(model_of_samples());
    d = workdir("names");
    assert run(["add", sample("cornerstore-2026-05-11.png")], d) == 0;
    assert run(["where", "caviar"], d) == 1;
    assert run(["delete", "7"], d) == 1;
    assert run(["delete", "1"], d) == 0;
    assert run(["delete", "1"], d) == 1;
    s = kept(d);
    assert s.receipts() == [] and s.shops() == [];
}

test "a wrong command line is status 2" {
    d = workdir("argv");
    for argv in [
        [],
        ["frob"],
        ["add"],
        ["where"],
        ["delete"],
        ["delete", "two"],
        ["spent", "--month", "May"],
        ["spent", "--month", "2026-13"],
        ["spent", "--by", "day"],
        ["shops", "extra"],
    ] {
        assert run(argv, d) == 2, f"{argv}";
    }
}

test "every command explains itself" {
    d = workdir("help");
    assert run(["--help"], d) == 0;
    for c in ["add", "shops", "receipts", "spent", "where", "delete", "ask"] {
        assert run([c, "--help"], d) == 0, c;
    }
    p = make_parser();
    assert "OPENAI_API_KEY" in p.format_help();
    assert "Exit status" in p.format_help();
}

test "the listings are laid out as columns" {
    assert shops_text([]).startswith("No shops yet");
    assert receipts_text([]).startswith("No receipts yet");
    assert shops_text([
        ShopRow(name="Corner Store 24", receipts=1, spent=943),
        ShopRow(name="Greenleaf Market", receipts=2, spent=3388),
    ])
        == "Corner Store 24   1 receipt        9.43\nGreenleaf Market  2 receipts      33.88";
    assert receipts_text([
        ReceiptRow(id=1, shop="Greenleaf Market", date="2026-05-03", lines=5, total=1362),
    ])
        == "#  date        shop              lines      total\n"
            "1  2026-05-03  Greenleaf Market      5      13.62";
    assert spent_text([Total(key="all", spent=4331)], "", "") == "Spent: 43.31";
    assert spent_text([], "2026-07", "shop") == "Nothing was spent in 2026-07.";
    assert spent_text(
        [Total(key="food", spent=788), Total(key="drink", spent=299)], "2026-05", "category"
    )
        == "Spent in 2026-05, by category:\n"
            "  food        7.88\n"
            "  drink       2.99\n"
            "  total      10.87";
    found = [
        ThingPrices(
            thing="Milk 1L",
            shops=[
                PriceAt(shop="Greenleaf Market", lowest=109, highest=119, bought=2),
                PriceAt(shop="Corner Store 24", lowest=145, highest=145, bought=1),
            ],
        ),
    ];
    assert where_text(found)
        == "Milk 1L\n"
            "  Greenleaf Market  1.09 to 1.19  (bought 2 times)\n"
            "  Corner Store 24   1.45  (bought 1 time)";
}

test "a month must be written YYYY-MM" {
    assert month_arg("2026-05") == "2026-05";
    for bad in ["2026-5", "May", "2026-00", "26-05"] {
        try {
            month_arg(bad);
            assert False, bad;
        } except argparse.ArgumentTypeError {}
    }
}
