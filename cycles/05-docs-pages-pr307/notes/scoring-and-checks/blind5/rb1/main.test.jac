import io;
import json;
import shutil;
import from stdjac { By, ByCall, ByError }

obj Fixed(By) {
    has replies: list[dict[str, any]] = [],
        failure: str = "",
        asked: int = 0;

    def invoke(call: ByCall) -> any {
        self.asked += 1;
        if self.failure {
            raise ByError(self.failure);
        }
        return call.decode(self.replies.pop(0));
    }
}

obj Ran {
    has status: int,
        out: str,
        err: str;
}

glob CORNER: dict[str, any] = {
         "shop": "Corner Store",
         "date": "2026-05-11",
         "lines": [
             {"thing": "milk", "qty": 1, "price": 1.45, "category": "DRINK"},
             {"thing": "paper towels", "qty": 1, "price": 4.2, "category": "HOUSEHOLD"},
         ],
     },
     GREENLEAF: dict[str, any] = {
         "shop": "Greenleaf Market",
         "date": "2026-06-01",
         "lines": [
             {"thing": "milk", "qty": 3, "price": 3.27, "category": "DRINK"},
             {"thing": "bananas", "qty": 6, "price": 1.5, "category": "FOOD"},
         ],
     };

def fresh_folder(name: str) {
    folder = os.path.join(os.environ["NEOJAC_TEST_DIR"], name);
    if os.path.exists(folder) {
        shutil.rmtree(folder);
    }
    os.makedirs(folder);
    os.chdir(folder);
    with open("corner.png", "wb") as f {
        f.write(b"\x89PNG\r\n\x1a\n" + b"\x00" * 64);
    }
    with open("greenleaf.jpg", "wb") as f {
        f.write(b"\xff\xd8\xff\xe0" + b"\x00" * 64);
    }
    with open("notes.txt", "wb") as f {
        f.write(b"not a photo");
    }
}

def cli(argv: list[str]) -> Ran {
    (out, err) = (io.StringIO(), io.StringIO());
    (was_out, was_err) = (sys.stdout, sys.stderr);
    sys.stdout = out;
    sys.stderr = err;
    try {
        status = run(argv);
    } finally {
        sys.stdout = was_out;
        sys.stderr = was_err;
    }
    return Ran(status=status, out=out.getvalue(), err=err.getvalue());
}

def kept -> list[any] {
    with open("receiptbox.json") as f {
        return json.load(f)["receipts"];
    }
}

with entry {
    os.environ["OPENAI_API_KEY"] = "sk-test";
    os.environ.pop("JAC_LLM_KEY", None);
    os.environ.pop("JAC_LLM_ADDRESS", None);
}

test "add reads each photo with the model and keeps it in this folder" {
    fresh_folder("add");
    fixed = Fixed(replies=[CORNER, GREENLEAF]);
    receipt_reader = fixed;
    ran = cli(["add", "corner.png", "greenleaf.jpg"]);
    assert ran.status == 0, ran.err;
    assert "Kept receipt 1: Corner Store, 2026-05-11, 2 lines, 5.65" in ran.out;
    assert "Kept receipt 2: Greenleaf Market, 2026-06-01, 2 lines, 4.77" in ran.out;
    assert fixed.asked == 2;
    assert [(r["number"], r["shop"], r["photo"]) for r in kept()] == [
        (1, "Corner Store", "corner.png"),
        (2, "Greenleaf Market", "greenleaf.jpg"),
    ];
    assert kept()[0]["lines"][1] == {
        "thing": "paper towels",
        "category": "household",
        "qty": 1.0,
        "price": 4.2,
    };
}

test "the plain commands read what an earlier run kept" {
    fresh_folder("plain");
    receipt_reader = Fixed(replies=[CORNER, GREENLEAF]);
    assert cli(["add", "corner.png", "greenleaf.jpg"]).status == 0;
    shops = cli(["shops"]);
    assert shops.status == 0;
    assert shops.out.splitlines() == [
        "Corner Store        1 receipt        5.65",
        "Greenleaf Market    1 receipt        4.77",
    ];
    assert "2026-05-11  Corner Store" in cli(["receipts"]).out;
    assert "Greenleaf" not in cli(["receipts", "--month", "2026-05"]).out;
    assert cli(["spent"]).out == "Spent in all: 10.42\n";
    assert cli(["spent", "--month", "2026-06"]).out == "Spent in 2026-06: 4.77\n";
    by_kind = cli(["spent", "--by", "category"]).out.splitlines();
    assert [l.split() for l in by_kind] == [
        ["drink", "4.72"],
        ["household", "4.20"],
        ["food", "1.50"],
        ["total", "10.42"],
    ];
    where = cli(["where", "Milk"]);
    assert where.status == 0;
    assert where.out.splitlines() == [
        "milk:",
        "  Greenleaf Market                1.09  (bought 1 time)",
        "  Corner Store                    1.45  (bought 1 time)",
    ];
}

test "delete takes the receipt and what only it mentioned, and is kept" {
    fresh_folder("delete");
    receipt_reader = Fixed(replies=[CORNER, GREENLEAF]);
    assert cli(["add", "corner.png", "greenleaf.jpg"]).status == 0;
    gone = cli(["delete", "1"]);
    assert gone.status == 0 and gone.out == "Deleted receipt 1.\n";
    assert [r["number"] for r in kept()] == [2];
    assert cli(["shops"]).out.splitlines() == ["Greenleaf Market    1 receipt        4.77"];
    assert cli(["where", "paper towels"]).status == 1;
    assert cli(["where", "milk"]).status == 0;
}

test "a wrong name or file exits 1" {
    fresh_folder("wrong");
    fixed = Fixed(replies=[CORNER]);
    receipt_reader = fixed;
    missing = cli(["delete", "7"]);
    assert missing.status == 1 and "there is no receipt 7" in missing.err;
    assert cli(["delete", "seven"]).status == 1;
    assert cli(["where", "caviar"]).status == 1;
    photo = cli(["add", "corner.png", "notes.txt"]);
    assert photo.status == 1 and "notes.txt is not a PNG or JPEG photo" in photo.err;
    assert cli(["add", "nowhere.png"]).status == 1;
    assert fixed.asked == 0 and not os.path.exists("receiptbox.json");
}

test "a wrong command line exits 2, and help exits 0" {
    fresh_folder("usage");
    assert cli([]).status == 2;
    assert cli(["fly"]).status == 2;
    assert cli(["add"]).status == 2;
    assert cli(["spent", "--by", "colour"]).status == 2;
    bad = cli(["spent", "--month", "May"]);
    assert bad.status == 2 and "YYYY-MM" in bad.err;
    help = cli(["--help"]);
    assert help.status == 0 and "where" in help.out and "Exit status" in help.out;
    for command in ["add", "shops", "receipts", "spent", "where", "delete", "ask"] {
        each = cli([command, "--help"]);
        assert each.status == 0 and f"usage: receiptbox {command}" in each.out;
    }
}

test "a model that cannot be used exits 3 in one line, and keeps nothing" {
    fresh_folder("model");
    receipt_reader = Fixed(failure="the model's API can't be reached: Connection refused");
    ran = cli(["add", "corner.png"]);
    assert ran.status == 3;
    assert ran.err
        == "receiptbox: can't read corner.png: no network: the model's API can't be reached\n";
    assert not os.path.exists("receiptbox.json");
    del os.environ["OPENAI_API_KEY"];
    assert cli(["add", "corner.png"]).status == 3;
    asked = cli(["ask"]);
    assert asked.status == 3 and asked.err == "receiptbox: no API key: set OPENAI_API_KEY\n";
}

test "a kept file that cannot be read is said, not shown as a traceback" {
    fresh_folder("broken");
    with open("receiptbox.json", "w") as f {
        f.write("{ not json");
    }
    ran = cli(["shops"]);
    assert ran.status == 1
        and ran.err.startswith("receiptbox: receiptbox.json in this folder can't be read");
}
