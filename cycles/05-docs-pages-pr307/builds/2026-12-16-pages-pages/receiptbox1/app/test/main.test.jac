import json;
import shutil;
import from stdjac { By, ByCall, ByError }

obj Canned(By) {
    has answers: list[dict[str, any]],
        asked: int = 0;

    def invoke(call: ByCall) -> any {
        answer = self.answers[self.asked % len(self.answers)];
        self.asked += 1;
        return call.decode(answer);
    }
}

obj Failing(By) {
    has message: str,
        asked: int = 0;

    def invoke(call: ByCall) -> any {
        self.asked += 1;
        raise ByError(self.message);
    }
}

def receipt(shop: str, day: str, lines: list[list[any]]) -> dict[str, any] {
    return {
        "is_receipt": True,
        "receipt": {
            "shop": shop,
            "date": day,
            "lines": [
                {
                    "thing": l[0],
                    "quantity": l[1],
                    "unit_price": l[2],
                    "price": l[3],
                    "category": l[4],
                }
                for l in lines
            ],
        },
    };
}

glob GREENLEAF: dict[str, any] = receipt(
    "Greenleaf Market",
    "2026-05-03",
    [["Milk 1L", 2, 1.19, 2.38, "FOOD"], ["Dish soap", 1, 2.75, 2.75, "HOUSEHOLD"]],
);

glob CORNER: dict[str, any] = receipt(
    "Corner Store",
    "2026-05-11",
    [["Milk 1L", 1, 1.45, 1.45, "FOOD"], ["Cola 2L", 2, 1.89, 3.78, "DRINK"]],
);

def folder(name: str) -> str {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], name);
    if os.path.exists(path) {
        shutil.rmtree(path);
    }
    os.makedirs(path);
    os.chdir(path);
    for photo in ["a.png", "b.png"] {
        with open(photo, "wb") as f {
            f.write(b"\x89PNG\r\n\x1a\n" + b"\x00" * 64);
        }
    }
    with open("c.jpg", "wb") as f {
        f.write(b"\xff\xd8\xff\xe0" + b"\x00" * 64);
    }
    return path;
}

def kept -> dict[str, any] {
    with open("receiptbox.json") as f {
        return json.load(f);
    }
}

test "help explains the program and each command" {
    assert run(["--help"]) == 0;
    for command in ["add", "shops", "receipts", "spent", "where", "delete", "ask"] {
        assert run([command, "--help"]) == 0, command;
    }
}

test "a wrong command line is status 2" {
    folder("cmdline");
    for argv in [
        [],
        ["nosuch"],
        ["add"],
        ["where"],
        ["delete"],
        ["delete", "first"],
        ["spent", "--month", "May"],
        ["spent", "--month", "2026-13"],
        ["spent", "--by", "colour"],
        ["receipts", "--month", "2026"],
    ] {
        assert run(argv) == 2, " ".join(argv);
    }
}

test "add keeps each receipt in the current folder" {
    folder("add");
    model = Canned(answers=[GREENLEAF, CORNER]);
    use_reader(model);
    assert run(["add", "a.png", "b.png"]) == 0;
    assert model.asked == 2;
    data = kept();
    assert [r["shop"] for r in data["receipts"]] == ["Greenleaf Market", "Corner Store"];
    assert data["receipts"][0]["lines"][0] == {
        "thing": "Milk 1L",
        "category": "food",
        "quantity": 2.0,
        "unit": 119,
        "price": 238,
    };
    assert data["receipts"][0]["photo"] == "a.png";
    assert data["next"] == 3;
}

test "a receipt already kept is not kept twice" {
    folder("twice");
    use_reader(Canned(answers=[GREENLEAF]));
    assert run(["add", "a.png"]) == 0;
    assert run(["add", "b.png"]) == 0;
    assert len(kept()["receipts"]) == 1;
}

test "a wrong photo is status 1 and nothing is sent to the model" {
    folder("wrongphoto");
    model = Canned(answers=[GREENLEAF]);
    use_reader(model);
    with open("notes.gif", "wb") as f {
        f.write(b"GIF89a" + b"\x00" * 10);
    }
    with open("big.png", "wb") as f {
        f.write(b"\x89PNG\r\n\x1a\n" + b"\x00" * (2 * 1024 * 1024));
    }
    assert run(["add", "a.png", "notes.gif"]) == 1;
    assert run(["add", "big.png"]) == 1;
    assert run(["add", "nothere.png"]) == 1;
    assert model.asked == 0;
    assert not os.path.exists("receiptbox.json");
}

test "a photo that is no receipt is status 1, and the others are still kept" {
    folder("noreceipt");
    use_reader(
        Canned(
            answers=[
                {"is_receipt": False, "receipt": {"shop": "", "date": "", "lines": []}},
                GREENLEAF,
            ],
        ),
    );
    assert run(["add", "a.png", "c.jpg"]) == 1;
    assert [r["photo"] for r in kept()["receipts"]] == ["c.jpg"];
}

test "a model that cannot be used is status 3, and what was read before is kept" {
    folder("nomodel");
    os.environ["OPENAI_API_KEY"] = "sk-test";
    use_reader(Canned(answers=[GREENLEAF]));
    assert run(["add", "a.png"]) == 0;
    for message in [
        "the model's API answered 401: {\"error\": {\"message\": \"Incorrect API key\"}}",
        "the model's API can't be reached: <urlopen error [Errno 61] Connection refused>",
        "read_photo: the model's reply doesn't fit its result (x): {}",
    ] {
        failing = Failing(message=message);
        use_reader(failing);
        assert run(["add", "b.png", "c.jpg"]) == 3, message;
        assert failing.asked == 1;
    }
    os.environ.pop("OPENAI_API_KEY", None);
    use_reader(Failing(message="the model's API answered 401: {\"error\": {}}"));
    assert run(["add", "b.png"]) == 3;
    assert len(kept()["receipts"]) == 1;
}

test "a reply whose receipt is not right is status 3" {
    folder("badreply");
    use_reader(
        Canned(answers=[receipt("Greenleaf Market", "3 May", [["Milk", 1, 1.0, 1.0, "FOOD"]])])
    );
    assert run(["add", "a.png"]) == 3;
    use_reader(Canned(answers=[{"is_receipt": True, "receipt": {"shop": "X", "lines": "none"}}]));
    assert run(["add", "a.png"]) == 3;
    assert not os.path.exists("receiptbox.json");
}

test "the plain commands work on what add kept" {
    folder("plain");
    use_reader(Canned(answers=[GREENLEAF, CORNER]));
    assert run(["add", "a.png", "b.png"]) == 0;
    for argv in [
        ["shops"],
        ["receipts"],
        ["receipts", "--lines"],
        ["receipts", "--month", "2026-05"],
        ["spent"],
        ["spent", "--month", "2026-05"],
        ["spent", "--by", "shop"],
        ["spent", "--month", "2026-06", "--by", "category"],
        ["where", "milk"],
        ["where", "Cola", "2L"],
    ] {
        assert run(argv) == 0, " ".join(argv);
    }
}

test "a wrong name is status 1" {
    folder("wrongname");
    use_reader(Canned(answers=[GREENLEAF]));
    assert run(["add", "a.png"]) == 0;
    assert run(["where", "caviar"]) == 1;
    assert run(["delete", "9"]) == 1;
    assert len(kept()["receipts"]) == 1;
}

test "delete removes the receipt and what only it mentioned, and keeps the rest" {
    folder("delete");
    use_reader(Canned(answers=[GREENLEAF, CORNER]));
    assert run(["add", "a.png", "b.png"]) == 0;
    assert run(["delete", "2"]) == 0;
    data = kept();
    assert [r["number"] for r in data["receipts"]] == [1];
    assert len(all_receipts()) == 1;
    assert [s.name for s in all_shops()] == ["Greenleaf Market"];
    assert sorted([t.name for t in all_things()]) == ["Dish soap", "Milk 1L"];
    assert run(["where", "cola"]) == 1;
    assert run(["delete", "2"]) == 1;
}

test "a data file that is not Receiptbox's is status 1, and is left as it was" {
    folder("broken");
    with open("receiptbox.json", "w") as f {
        f.write("[1, 2");
    }
    assert run(["shops"]) == 1;
    with open("receiptbox.json") as f {
        assert f.read() == "[1, 2";
    }
}
