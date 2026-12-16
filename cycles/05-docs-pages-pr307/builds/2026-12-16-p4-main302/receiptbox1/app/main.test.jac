import io;
import os;
import from stdjac { By, ByCall, ByError }

obj Canned(By) {
    has answers: list[dict[str, any]] = [],
        calls: int = 0;

    def invoke(call: ByCall) -> any {
        self.calls += 1;
        return call.decode(self.answers[(self.calls - 1) % len(self.answers)]);
    }
}

obj Failing(By) {
    has calls: int = 0;

    def invoke(call: ByCall) -> any {
        self.calls += 1;
        raise ByError(
            "the model's API can't be reached: <urlopen error [Errno 8] nodename nor servname "
            "provided>",
        );
    }
}

glob CORNER: dict[str, any] = {
    "shop": "CORNER STORE 24",
    "date": "2026-05-11",
    "total": 9.43,
    "lines": [
        {"thing": "Milk 1L", "qty": 1, "price": 1.45, "amount": 1.45, "category": "FOOD"},
        {"thing": "Cola 2L", "qty": 2, "price": 1.89, "amount": 3.78, "category": "DRINK"},
        {"thing": "Paper towels", "qty": 1, "price": 4.20, "amount": 4.20, "category": "HOUSEHOLD"},
    ],
};

glob GREENLEAF: dict[str, any] = {
    "shop": "GREENLEAF MARKET",
    "date": "2026-06-01",
    "total": 20.26,
    "lines": [
        {"thing": "Milk 1L", "qty": 3, "price": 1.09, "amount": 3.27, "category": "FOOD"},
        {"thing": "Coffee beans", "qty": 1, "price": 8.50, "amount": 8.50, "category": "DRINK"},
        {"thing": "Bananas", "qty": 6, "price": 0.25, "amount": 1.50, "category": "FOOD"},
        {
            "thing": "Laundry liquid",
            "qty": 1,
            "price": 6.99,
            "amount": 6.99,
            "category": "HOUSEHOLD",
        },
    ],
};

def folder(name: str) -> str {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], name);
    if os.path.exists(path) {
        for f in os.listdir(path) {
            os.remove(os.path.join(path, f));
        }
    } else {
        os.makedirs(path);
    }
    os.chdir(path);
    return path;
}

def photo(name: str, seed: int = 0) -> str {
    with open(name, "wb") as f {
        f.write(b"\x89PNG\r\n\x1a\n" + bytes([seed]) * 64);
    }
    return name;
}

def cli(argv: list[str]) -> tuple[int, str, str] {
    (out, err) = (io.StringIO(), io.StringIO());
    (old_out, old_err) = (sys.stdout, sys.stderr);
    sys.stdout = out;
    sys.stderr = err;
    try {
        status = run(argv);
    } finally {
        sys.stdout = old_out;
        sys.stderr = old_err;
    }
    return (status, out.getvalue(), err.getvalue());
}

test "add reads photos, keeps them in the folder, and the commands find them" {
    folder("add");
    stand_in = Canned(answers=[CORNER, GREENLEAF]);
    use_reader(stand_in);
    (status, out, err) = cli(["add", photo("corner.png", 1), photo("green.png", 2)]);
    assert status == 0, err;
    assert stand_in.calls == 2;
    assert "Receipt 1: CORNER STORE 24, 2026-05-11, 9.43" in out;
    assert "Receipt 2: GREENLEAF MARKET, 2026-06-01, 20.26" in out;
    assert "household" in out;
    assert os.path.exists("receiptbox.json");
    (status, out, _) = cli(["receipts"]);
    assert status == 0;
    assert "CORNER STORE 24" in out and "20.26" in out;
    out = cli(["spent"])[1];
    assert out == "Spent: 29.69\n";
    out = cli(["spent", "--month", "2026-05", "--by", "category"])[1];
    assert "drink" in out and "3.78" in out and "total" in out and "9.43" in out;
    out = cli(["shops"])[1];
    assert "GREENLEAF MARKET" in out;
    out = cli(["where", "milk"])[1];
    assert out.index("GREENLEAF MARKET    1.09") < out.index("CORNER STORE 24     1.45"), out;
}

test "a photo kept already is not read again" {
    folder("again");
    stand_in = Canned(answers=[CORNER]);
    use_reader(stand_in);
    cli(["add", photo("corner.png", 1)]);
    (status, out, _) = cli(["add", "corner.png"]);
    assert status == 0;
    assert "kept already, as receipt 1" in out;
    assert stand_in.calls == 1;
}

test "a photo that is not PNG or JPEG is refused before the model is asked" {
    folder("refused");
    stand_in = Canned(answers=[CORNER]);
    use_reader(stand_in);
    with open("notes.txt", "w") as f {
        f.write("not a photo");
    }
    (status, out, err) = cli(["add", photo("good.png"), "notes.txt", "gone.jpg"]);
    assert status == 1;
    assert stand_in.calls == 0;
    assert "notes.txt: is not a PNG or JPEG photo" in err;
    assert "gone.jpg: there is no such file" in err;
    assert "nothing was read" in err;
    assert not os.path.exists("receiptbox.json");
}

test "a model that can't be used is status 3, in one line" {
    folder("nomodel");
    use_reader(Failing());
    (status, out, err) = cli(["add", photo("corner.png")]);
    assert status == 3;
    assert err == "receiptbox: the model can't be reached: no network, or the server is down\n";
    assert "Traceback" not in out + err;
}

test "a picture with no receipt lines is a wrong file" {
    folder("cat");
    use_reader(Canned(answers=[{"shop": "", "date": "", "lines": []}]));
    (status, _, err) = cli(["add", photo("cat.png")]);
    assert status == 1;
    assert "no lines could be read" in err;
}

test "delete removes a receipt for good" {
    folder("delete");
    use_reader(Canned(answers=[CORNER, GREENLEAF]));
    cli(["add", photo("a.png", 1), photo("b.png", 2)]);
    (status, out, _) = cli(["delete", "1"]);
    assert status == 0;
    assert "Removed receipt 1 (CORNER STORE 24" in out;
    assert "shop CORNER STORE 24" in out and "thing Cola 2L" in out and "thing Paper towels" in out;
    assert "thing Milk 1L" not in out;
    out = cli(["shops"])[1];
    assert "CORNER" not in out;
    (status, _, err) = cli(["delete", "1"]);
    assert status == 1;
    assert "there is no receipt 1" in err;
}

test "exit status 2 for a wrong command line" {
    folder("line");
    assert cli([])[0] == 2;
    assert cli(["bogus"])[0] == 2;
    assert cli(["add"])[0] == 2;
    assert cli(["delete", "first"])[0] == 2;
    assert cli(["spent", "--by", "day"])[0] == 2;
    (status, _, err) = cli(["spent", "--month", "May"]);
    assert status == 2;
    assert "YYYY-MM" in err;
}

test "exit status 1 for a wrong name or file" {
    folder("names");
    assert cli(["where", "milk"])[0] == 1;
    assert cli(["delete", "3"])[0] == 1;
    with open("receiptbox.json", "w") as f {
        f.write("[1, 2");
    }
    (status, _, err) = cli(["receipts"]);
    assert status == 1;
    assert "not a Receiptbox file" in err;
}

test "an empty folder lists nothing and says how to start" {
    folder("empty");
    (status, out, _) = cli(["receipts"]);
    assert status == 0;
    assert "receiptbox add PHOTO" in out;
    assert cli(["spent"])[1] == "Nothing spent.\n";
}

test "every command explains itself" {
    folder("help");
    (status, out, _) = cli(["--help"]);
    assert status == 0;
    for word in ["add", "shops", "receipts", "spent", "where", "delete", "ask", "exit status"] {
        assert word in out, word;
    }
    for command in ["add", "shops", "receipts", "spent", "where", "delete", "ask"] {
        (status, out, _) = cli([command, "--help"]);
        assert status == 0, command;
        assert out.startswith(f"usage: receiptbox {command}"), out;
    }
    assert "PNG or JPEG" in cli(["add", "--help"])[1];
    assert "only reads" in cli(["ask", "--help"])[1];
}
