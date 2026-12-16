import os;
import tempfile;
import from stdjac { By, ByCall }

glob PNG: bytes = bytes.fromhex(
    "89504e470d0a1a0a0000000d49484452000000010000000108000000003a7e9b550000000a49444154789c63f80f0001010100b138f6140000000049454e44ae426082",
);

obj Fixed(By) {
    has answers: list[dict[str, any]],
        asked: int = 0;

    def invoke(call: ByCall) -> any {
        answer = self.answers[self.asked % len(self.answers)];
        self.asked += 1;
        return call.decode(answer);
    }
}

def corner_store -> dict[str, any] {
    return {
        "shop": "CORNER STORE 24",
        "date": "2026-05-11",
        "lines": [
            {
                "thing": "Milk 1L",
                "quantity": 1,
                "unit_price": 1.45,
                "amount": 1.45,
                "category": "DRINK",
            },
            {
                "thing": "Paper towels",
                "quantity": 1,
                "unit_price": 4.2,
                "amount": 4.2,
                "category": "HOUSEHOLD",
            },
        ],
    };
}

def in_new_folder -> str {
    folder = tempfile.mkdtemp();
    os.chdir(folder);
    os.environ["OPENAI_API_KEY"] = "sk-test";
    return folder;
}

def photo(name: str, extra: bytes = b"") -> str {
    with open(name, "wb") as f {
        f.write(PNG + extra);
    }
    return name;
}

test "help explains itself and a wrong command line is status 2" {
    assert run(["--help"]) == 0;
    assert run(["add", "--help"]) == 0;
    assert run(["spent", "--help"]) == 0;
    assert run([]) == 2;
    assert run(["buy"]) == 2;
    assert run(["add"]) == 2;
    assert run(["spent", "--month", "May"]) == 2;
    assert run(["spent", "--month", "2026-13"]) == 2;
    assert run(["spent", "--by", "colour"]) == 2;
    assert run(["delete", "first"]) == 2;
    assert run(["where"]) == 2;
}

test "photos are read, kept in the current folder, and listed" {
    folder = in_new_folder();
    fixed = Fixed(answers=[corner_store()]);
    READER = fixed;
    assert run(["add", photo("a.png")]) == 0;
    assert os.path.exists(os.path.join(folder, "receiptbox.json"));
    assert run(["add", "a.png"]) == 0;
    assert fixed.asked == 1;
    open_book();
    rs = receipt_summaries();
    assert [(r.number, r.shop, r.date, r.total) for r in rs] == [
        (1, "CORNER STORE 24", "2026-05-11", 5.65),
    ];
    assert run(["shops"]) == 0;
    assert run(["receipts", "--month", "2026-05"]) == 0;
    assert run(["spent", "--month", "2026-05", "--by", "category"]) == 0;
    assert run(["where", "milk"]) == 0;
    assert run(["where", "cheese"]) == 1;
}

test "a refused photo stops the command before the model is asked" {
    in_new_folder();
    fixed = Fixed(answers=[corner_store()]);
    READER = fixed;
    with open("scan.gif", "wb") as f {
        f.write(b"GIF89a....");
    }
    assert run(["add", photo("a.png"), "scan.gif"]) == 1;
    assert run(["add", photo("big.png", bytes(2 * 1024 * 1024))]) == 1;
    assert run(["add", "missing.jpg"]) == 1;
    assert fixed.asked == 0;
    assert not os.path.exists("receiptbox.json");
}

test "a photo with nothing bought on it is not kept" {
    in_new_folder();
    READER = Fixed(answers=[{"shop": "", "date": "", "lines": []}]);
    assert run(["add", photo("cat.png")]) == 1;
    open_book();
    assert receipt_summaries() == [];
}

test "a receipt without a date is kept with today's" {
    in_new_folder();
    answer = corner_store();
    answer["date"] = "";
    READER = Fixed(answers=[answer]);
    assert run(["add", photo("a.png")]) == 0;
    open_book();
    assert len(receipt_summaries()[0].date) == 10;
}

test "a model that cannot be used is status 3, and what was read before is kept" {
    in_new_folder();
    READER = Fixed(answers=[corner_store(), {"shop": "Nowhere", "lines": 7}]);
    assert run(["add", photo("a.png"), photo("b.png", b"\x00")]) == 3;
    open_book();
    assert len(receipt_summaries()) == 1;
    del os.environ["OPENAI_API_KEY"];
    assert run(["add", photo("c.png", b"\x01")]) == 3;
    assert run(["ask"]) == 3;
}

test "a receipt is deleted by its number, and a wrong number is status 1" {
    in_new_folder();
    READER = Fixed(answers=[corner_store()]);
    assert run(["add", photo("a.png")]) == 0;
    assert run(["delete", "2"]) == 1;
    assert run(["delete", "1"]) == 0;
    assert run(["delete", "1"]) == 1;
    open_book();
    assert shop_totals() == [];
    assert run(["where", "milk"]) == 1;
}

test "a kept file that cannot be read is status 1" {
    in_new_folder();
    with open("receiptbox.json", "w") as f {
        f.write("{\"receipts\": 3}");
    }
    assert run(["shops"]) == 1;
}
