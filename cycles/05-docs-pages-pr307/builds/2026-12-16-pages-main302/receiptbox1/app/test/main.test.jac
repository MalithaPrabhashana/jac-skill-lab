import json;
import from stdjac { By, ByCall, ByError }

obj Answers(By) {
    has answers: list[dict[str, any]] = [],
        asked: int = 0,
        fail: str = "";

    def invoke(call: ByCall) -> any {
        self.asked += 1;
        if self.fail {
            raise ByError(self.fail);
        }
        return call.decode(self.answers[self.asked - 1]);
    }
}

glob PNG: bytes = b"\x89PNG\r\n\x1a\n" + b"\x00" * 64,
     CORNER: dict[str, any] = {
         "shop": "Corner Store 24",
         "date": "2026-05-11",
         "lines": [
             {"thing": "Milk 1L", "qty": 1, "unit_price": 1.45, "amount": 1.45, "category": "FOOD"},
             {
                 "thing": "Cola 2L",
                 "qty": 2,
                 "unit_price": 1.89,
                 "amount": 3.78,
                 "category": "DRINK",
             },
         ],
     },
     GREENLEAF: dict[str, any] = {
         "shop": "Greenleaf Market",
         "date": "2026-06-01",
         "lines": [
             {"thing": "Milk 1L", "qty": 3, "unit_price": 1.09, "amount": 3.27, "category": "FOOD"},
             {
                 "thing": "Laundry liquid",
                 "qty": 1,
                 "unit_price": 6.99,
                 "amount": 6.99,
                 "category": "HOUSEHOLD",
             },
         ],
     };

def folder(name: str) -> str {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], name);
    os.makedirs(path, exist_ok=True);
    os.chdir(path);
    for kept in os.listdir(path) {
        os.remove(os.path.join(path, kept));
    }
    with open("receipt.png", "wb") as f {
        f.write(PNG);
    }
    with open("receipt2.jpg", "wb") as f {
        f.write(b"\xff\xd8\xff\xe0" + b"\x00" * 64);
    }
    return path;
}

def kept_file -> dict[str, any] {
    with open("receiptbox.json") as f {
        return json.load(f);
    }
}

test "add reads each photo and keeps it in the current folder" {
    folder("add");
    model = Answers(answers=[CORNER, GREENLEAF]);
    READER = model;
    assert run(["add", "receipt.png", "receipt2.jpg"]) == 0;
    assert model.asked == 2;
    kept = kept_file();
    assert [r["shop"] for r in kept["receipts"]] == ["Corner Store 24", "Greenleaf Market"];
    assert kept["receipts"][0]["photo"] == "receipt.png";
    assert {t["name"]: t["category"] for t in kept["things"]}["Laundry liquid"] == "household";
    assert run(["shops"]) == 0;
    assert [s.name for s in shops()] == ["Corner Store 24", "Greenleaf Market"];
    assert run(["where", "milk"]) == 0;
    assert [(p.shop, p.lowest) for p in where("milk")] == [
        ("Greenleaf Market", 109),
        ("Corner Store 24", 145),
    ];
}

test "a photo that is refused stops add before the model is asked" {
    folder("refused");
    with open("notes.png", "w") as f {
        f.write("not a picture");
    }
    model = Answers(answers=[CORNER]);
    READER = model;
    assert run(["add", "receipt.png", "notes.png"]) == 1;
    assert run(["add", "missing.jpg"]) == 1;
    assert model.asked == 0;
    assert not os.path.exists("receiptbox.json");
}

test "when the model cannot be used, add exits with status 3 and keeps what it read" {
    folder("model");
    READER = Answers(answers=[CORNER]);
    assert run(["add", "receipt.png"]) == 0;
    READER = Answers(
        fail="the model's API answered 401: {\"error\": {\"code\": \"invalid_api_key\"}}"
    );
    assert run(["add", "receipt2.jpg"]) == 3;
    assert len(kept_file()["receipts"]) == 1;
}

test "delete removes a receipt from the kept file" {
    folder("delete");
    READER = Answers(answers=[CORNER, GREENLEAF]);
    assert run(["add", "receipt.png", "receipt2.jpg"]) == 0;
    assert run(["delete", "1"]) == 0;
    kept = kept_file();
    assert [r["number"] for r in kept["receipts"]] == [2];
    assert sorted([t["name"] for t in kept["things"]]) == ["Laundry liquid", "Milk 1L"];
    assert run(["delete", "1"]) == 1;
    assert run(["receipts", "--lines"]) == 0;
}

test "exit statuses: 1 a wrong name, 2 a wrong command line, 0 for help" {
    folder("statuses");
    assert run(["where", "caviar"]) == 1;
    assert run(["delete", "7"]) == 1;
    assert run([]) == 2;
    assert run(["nope"]) == 2;
    assert run(["add"]) == 2;
    assert run(["delete", "seven"]) == 2;
    assert run(["spent", "--month", "May"]) == 2;
    assert run(["spent", "--by", "colour"]) == 2;
    assert run(["--help"]) == 0;
    for command in ["add", "shops", "receipts", "spent", "where", "delete", "ask"] {
        assert run([command, "--help"]) == 0, command;
    }
    assert run(["spent", "--month", "2026-05", "--by", "shop"]) == 0;
}

test "a kept file that is not receiptbox's is a wrong file" {
    folder("broken");
    with open("receiptbox.json", "w") as f {
        f.write("[1, 2");
    }
    assert run(["shops"]) == 1;
}
