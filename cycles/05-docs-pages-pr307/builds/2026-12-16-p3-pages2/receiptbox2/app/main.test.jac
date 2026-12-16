import json;
import os;
import from stdjac { By, ByCall, ByError }

obj Fixed(By) {
    has reply: dict[str, any] = {},
        failure: str = "",
        asked: int = 0;

    def invoke(call: ByCall) -> any {
        self.asked += 1;
        if self.failure {
            raise ByError(self.failure);
        }
        return call.decode(self.reply);
    }
}

glob CORNER: dict[str, any] = {
    "is_receipt": True,
    "shop": "Corner Store 24",
    "date": "2026-05-11",
    "lines": [
        {
            "thing": "Milk 1L",
            "category": "FOOD",
            "quantity": 1,
            "unit_price": 1.45,
            "line_total": 1.45,
        },
        {
            "thing": "Cola 2L",
            "category": "DRINK",
            "quantity": 2,
            "unit_price": 1.89,
            "line_total": 3.78,
        },
    ],
};

def folder(name: str) -> str {
    where = os.path.join(os.environ["NEOJAC_TEST_DIR"], name);
    os.makedirs(where, exist_ok=True);
    os.chdir(where);
    for name in os.listdir(where) {
        os.remove(os.path.join(where, name));
    }
    with open("receipt.png", "wb") as f {
        f.write(b"\x89PNG\r\n\x1a\n a receipt");
    }
    return where;
}

def kept -> list[dict[str, any]] {
    if not os.path.exists("receiptbox.json") {
        return [];
    }
    with open("receiptbox.json") as f {
        return json.load(f)["receipts"];
    }
}

def status_of_line(argv: list[str]) -> int {
    try {
        return run(argv);
    } except SystemExit as e {
        return int(e.code or 0);
    }
}

test "add reads a photo with the model and keeps it in the current folder" {
    folder("add");
    os.environ["OPENAI_API_KEY"] = "sk-test";
    fixed = Fixed(reply=CORNER);
    reader = fixed;
    assert run(["add", "receipt.png"]) == 0;
    assert fixed.asked == 1;
    got = kept();
    assert len(got) == 1;
    assert got[0]["shop"] == "Corner Store 24" and got[0]["date"] == "2026-05-11";
    assert [
        (l["thing"], l["category"], l["qty"], l["price"], l["amount"])
        for l in got[0]["lines"]
    ] == [("Milk 1L", "food", 1.0, 145, 145), ("Cola 2L", "drink", 2.0, 189, 378)];
}

test "a wrong file is refused with status 1, before the model is asked" {
    folder("wrong-file");
    os.environ["OPENAI_API_KEY"] = "sk-test";
    fixed = Fixed(reply=CORNER);
    reader = fixed;
    with open("notes.txt", "w") as f {
        f.write("not a photo");
    }
    assert run(["add", "receipt.png", "notes.txt"]) == 1;
    assert run(["add", "absent.jpg"]) == 1;
    assert fixed.asked == 0;
    assert kept() == [];
}

test "a model that cannot be used is status 3, and nothing is kept" {
    folder("no-model");
    for name in ["OPENAI_API_KEY", "JAC_LLM_KEY", "JAC_LLM_ADDRESS"] {
        if name in os.environ {
            del os.environ[name];
        }
    }
    fixed = Fixed(reply=CORNER);
    reader = fixed;
    assert run(["add", "receipt.png"]) == 3;
    assert run(["ask"]) == 3;
    assert fixed.asked == 0;
    os.environ["OPENAI_API_KEY"] = "sk-wrong";
    reader = Fixed(failure="the model's API answered 401: {\"error\": \"invalid key\"}");
    assert run(["add", "receipt.png"]) == 3;
    reader = Fixed(reply={"shop": ["not", "a", "name"]});
    assert run(["add", "receipt.png"]) == 3;
    assert kept() == [];
}

test "a wrong name is status 1" {
    folder("wrong-name");
    assert run(["where", "caviar"]) == 1;
    assert run(["delete", "3"]) == 1;
    assert run(["delete", "third"]) == 1;
    assert run(["show", "3"]) == 1;
}

test "a wrong command line is status 2, and help is status 0" {
    folder("command-line");
    assert status_of_line([]) == 2;
    assert status_of_line(["frobnicate"]) == 2;
    assert status_of_line(["spent", "--month", "May"]) == 2;
    assert status_of_line(["spent", "--by", "colour"]) == 2;
    assert status_of_line(["add"]) == 2;
    assert status_of_line(["--help"]) == 0;
    assert status_of_line(["where", "--help"]) == 0;
}

test "delete keeps the change in the file" {
    folder("delete");
    os.environ["OPENAI_API_KEY"] = "sk-test";
    reader = Fixed(reply=CORNER);
    assert run(["add", "receipt.png"]) == 0;
    assert len(kept()) == 1;
    for r in all_receipts() {
        delete_receipt(r.num);
    }
    assert run(["delete", "1"]) == 0;
    assert kept() == [];
}

test "the plain commands work on what was kept" {
    folder("plain");
    os.environ["OPENAI_API_KEY"] = "sk-test";
    reader = Fixed(reply=CORNER);
    assert run(["add", "receipt.png"]) == 0;
    for args in [
        ["shops"],
        ["receipts", "--month", "2026-05"],
        ["spent", "--by", "category"],
        ["where", "milk"],
        ["show", "#1"],
    ] {
        assert run(args) == 0, f"{args} failed";
    }
}
