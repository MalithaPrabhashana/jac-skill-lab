import io;
import os;
import shutil;

def project_dir -> str {
    return os.environ["NEOJAC_TEST_DIR"].split(os.sep + ".jac" + os.sep)[0];
}

def sample(name: str) -> str {
    return os.path.join(project_dir(), "samples", name);
}

def fresh_folder -> str {
    folder = os.path.join(os.environ["NEOJAC_TEST_DIR"], "folder");
    if os.path.exists(folder) {
        shutil.rmtree(folder);
    }
    os.makedirs(folder);
    os.chdir(folder);
    for name in ["OPENAI_API_KEY", "JAC_LLM_KEY", "JAC_LLM_ADDRESS"] {
        if name in os.environ {
            del os.environ[name];
        }
    }
    return folder;
}

def corner_answer -> dict[str, any] {
    return {
        "is_receipt": True,
        "shop": "CORNER STORE 24",
        "date": "2026-05-11",
        "lines": [
            {
                "thing": "Milk 1L",
                "quantity": 1,
                "unit_price": 1.45,
                "amount": 1.45,
                "category": "FOOD",
            },
            {
                "thing": "Cola 2L",
                "quantity": 2,
                "unit_price": 1.89,
                "amount": 3.78,
                "category": "DRINK",
            },
            {
                "thing": "Paper towels",
                "quantity": 1,
                "unit_price": 4.20,
                "amount": 4.20,
                "category": "HOUSEHOLD",
            },
        ],
    };
}

def leaf_answer -> dict[str, any] {
    return {
        "is_receipt": True,
        "shop": "GREENLEAF MARKET",
        "date": "2026-06-01",
        "lines": [
            {
                "thing": "Milk 1L",
                "quantity": 3,
                "unit_price": 1.09,
                "amount": 3.27,
                "category": "FOOD",
            },
            {
                "thing": "Coffee beans",
                "quantity": 1,
                "unit_price": 8.50,
                "amount": 8.50,
                "category": "DRINK",
            },
        ],
    };
}

test "add reads photos with the model and keeps them between runs" {
    fresh_folder();
    s = StandIn(answers=[corner_answer(), leaf_answer()]);
    use_stand_in(s);
    assert run(["add", sample("cornerstore-2026-05-11.png"), sample("greenleaf-2026-06-01.png")])
        == 0;
    assert len(s.asked) == 2;
    assert os.path.exists("receiptbox.json");
    assert run(["receipts"]) == 0;
    assert [(r.number, r.shop, round(r.total, 2)) for r in receipt_rows()] == [
        (1, "CORNER STORE 24", 9.43),
        (2, "GREENLEAF MARKET", 11.77),
    ];
    open_book();
    assert [r.number for r in receipt_rows()] == [1, 2];
    assert run(["add", sample("cornerstore-2026-05-11.png")]) == 0;
    assert len(s.asked) == 2;
    assert len(receipt_rows()) == 2;
}

test "the plain commands answer, and delete takes only what nothing else mentions" {
    fresh_folder();
    use_stand_in(StandIn(answers=[corner_answer(), leaf_answer()]));
    assert run(["add", sample("cornerstore-2026-05-11.png"), sample("greenleaf-2026-06-01.png")])
        == 0;
    for argv in [
        ["shops"],
        ["receipts", "--month", "2026-05"],
        ["show", "2"],
        ["spent"],
        ["spent", "--month", "2026-06", "--by", "category"],
        ["spent", "--by", "shop"],
        ["where", "milk"],
    ] {
        assert run(argv) == 0, f"{argv}";
    }
    assert run(["delete", "1"]) == 0;
    open_book();
    assert [r.number for r in receipt_rows()] == [2];
    assert [s.name for s in shop_rows()] == ["GREENLEAF MARKET"];
    assert prices_of("cola") == [] and prices_of("paper towels") == [];
    assert len(prices_of("milk")[0].shops) == 1;
}

test "a wrong name or file exits 1" {
    fresh_folder();
    s = StandIn(answers=[corner_answer()]);
    use_stand_in(s);
    with open("notes.txt", "w") as f {
        f.write("not a photo");
    }
    assert run(["add", sample("cornerstore-2026-05-11.png"), "notes.txt"]) == 1;
    assert run(["add", "missing.png"]) == 1;
    assert s.asked == [];
    assert run(["show", "7"]) == 1;
    assert run(["delete", "7"]) == 1;
    assert run(["where", "bananas"]) == 1;
    with open("receiptbox.json", "w") as f {
        f.write("{broken");
    }
    assert run(["shops"]) == 1;
}

test "a picture that is not a receipt is not kept" {
    fresh_folder();
    use_stand_in(StandIn(answers=[{"is_receipt": False, "shop": "", "date": "", "lines": []}]));
    assert run(["add", sample("cornerstore-2026-05-11.png")]) == 1;
    assert receipt_rows() == [];
}

test "a wrong command line exits 2, and help exits 0" {
    fresh_folder();
    assert run([]) == 2;
    assert run(["frob"]) == 2;
    assert run(["add"]) == 2;
    assert run(["spent", "--month", "2026-13"]) == 2;
    assert run(["spent", "--month", "May"]) == 2;
    assert run(["spent", "--by", "colour"]) == 2;
    assert run(["delete"]) == 2;
    assert run(["--help"]) == 0;
    for command in ["add", "shops", "receipts", "show", "spent", "where", "delete", "ask"] {
        assert run([command, "--help"]) == 0, command;
    }
}

test "a model that can't be used exits 3" {
    fresh_folder();
    use_stand_in(None);
    assert run(["add", sample("cornerstore-2026-05-11.png")]) == 3;
    assert run(["ask"]) == 3;
    use_stand_in(
        StandIn(
            failure="the model's API answered 401: {\"error\": {\"message\": \"Incorrect API key "
                "provided\"}}",
        ),
    );
    assert run(["add", sample("cornerstore-2026-05-11.png")]) == 3;
    use_stand_in(StandIn(answers=[{"shop": 3}]));
    assert run(["add", sample("cornerstore-2026-05-11.png")]) == 3;
    assert receipt_rows() == [];
}

test "ask answers each question until the chat ends, changing nothing" {
    fresh_folder();
    use_stand_in(StandIn(answers=[corner_answer()]));
    assert run(["add", sample("cornerstore-2026-05-11.png")]) == 0;
    kept = open("receiptbox.json").read();
    s = StandIn(
        turns=[
            [
                Step(tool="spent", args={"month": "2026-05", "split": "category"}),
                Step(text="6.77."),
            ],
            [Step(text="Corner Store 24.")],
        ],
    );
    use_stand_in(s);
    sys.stdin = io.StringIO("drinks in May?\nwhere is milk?\n");
    assert run(["ask"]) == 0;
    assert len(s.asked) == 2;
    assert len(s.conversation) == 4;
    assert open("receiptbox.json").read() == kept;
}

test "a model that fails in the chat exits 3" {
    fresh_folder();
    use_stand_in(StandIn(failure="the model's API can't be reached: <urlopen error>"));
    sys.stdin = io.StringIO("hello\n");
    assert run(["ask"]) == 3;
}
