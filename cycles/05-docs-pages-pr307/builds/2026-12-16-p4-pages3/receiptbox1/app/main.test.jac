import io;
import json;
import tempfile;
import from stdjac { By, ByCall, ByEvent, ByStreams, ByTool, Message }

glob GREENLEAF: dict[str, any] = {
    "is_receipt": True,
    "shop": "Greenleaf Market",
    "date": "2026-05-03",
    "total": 7.53,
    "lines": [
        {"thing": "Milk 1L", "qty": 2, "each": 1.19, "total": 2.38, "category": "DRINK"},
        {"thing": "Bread", "qty": 1, "each": 2.40, "total": 2.40, "category": "FOOD"},
        {"thing": "Dish soap", "qty": 1, "each": 2.75, "total": 2.75, "category": "HOUSEHOLD"},
    ],
};

glob CORNER: dict[str, any] = {
    "is_receipt": True,
    "shop": "Corner Store 24",
    "date": "2026-05-11",
    "total": 5.23,
    "lines": [
        {"thing": "Milk 1L", "qty": 1, "each": 1.45, "total": 1.45, "category": "DRINK"},
        {"thing": "Cola 2L", "qty": 2, "each": 1.89, "total": 3.78, "category": "DRINK"},
    ],
};

obj Fixed(By) {
    has replies: list[dict[str, any]] = [],
        failure: str = "",
        asked: int = 0;

    def invoke(call: ByCall) -> any {
        self.asked += 1;
        if self.failure {
            raise ByError(self.failure);
        }
        return call.decode(self.replies[(self.asked - 1) % len(self.replies)]);
    }
}

obj Scripted(ByStreams) {
    has tools: list[ByTool] = [],
        conversation: list[Message] = [],
        failure: str = "",
        heard: list[str] = [];

    def stream(call: ByCall) -> Iterator[ByEvent] {
        if self.failure {
            raise ByError(self.failure);
        }
        question = str(call.args["question"]);
        self.heard.append(question);
        turn = len(self.conversation) // 2 + 1;
        tool = [t for t in self.tools if t.name == "spending"][0];
        rows = tool.call({"month": "2026-05", "by_what": "category"}).value;
        drink = [r for r in rows if r["key"] == "drink"][0]["total"];
        yield ByEvent(kind=ByEventKind.TOOL_CALL, tool="spending");
        for piece in [f"Turn {turn}: ", "you spent ", f"{drink:.2f} ", "on drinks."] {
            yield ByEvent(kind=ByEventKind.TEXT, text=piece);
        }
        self.conversation.append(Message(role="user", parts=[]));
        self.conversation.append(Message(role="assistant", parts=[]));
        yield ByEvent(kind=ByEventKind.DONE, text="");
    }
}

obj Ran {
    has status: int,
        out: str,
        err: str;
}

def ran(argv: list[str], stdin: str = "") -> Ran {
    (old_out, old_err, old_in) = (sys.stdout, sys.stderr, sys.stdin);
    (out, err) = (io.StringIO(), io.StringIO());
    sys.stdout = out;
    sys.stderr = err;
    sys.stdin = io.StringIO(stdin);
    try {
        status = run(argv);
    } finally {
        sys.stdout = old_out;
        sys.stderr = old_err;
        sys.stdin = old_in;
    }
    return Ran(status=status, out=out.getvalue(), err=err.getvalue());
}

def in_new_folder {
    os.chdir(tempfile.mkdtemp());
    os.environ["OPENAI_API_KEY"] = "sk-test";
    os.environ.pop("JAC_LLM_ADDRESS", None);
}

def photo(name: str, mark: str) -> str {
    head = b"\xff\xd8\xff\xe0" if name.endswith(".jpg") else b"\x89PNG\r\n\x1a\n";
    with open(name, "wb") as f {
        f.write(head + mark.encode() * 20);
    }
    return name;
}

def kept -> dict[str, any] {
    with open("receiptbox.json") as f {
        return json.load(f);
    }
}

def two_receipts -> Fixed {
    fixed = Fixed(replies=[GREENLEAF, CORNER]);
    reader = fixed;
    assert ran(["add", photo("g.png", "g"), photo("c.jpg", "c")]).status == 0;
    return fixed;
}

test "add keeps the shop, the date and every line, each with a category" {
    in_new_folder();
    fixed = two_receipts();
    assert fixed.asked == 2;
    receipts = kept()["receipts"];
    assert [r["shop"] for r in receipts] == ["Greenleaf Market", "Corner Store 24"];
    assert receipts[0]["date"] == "2026-05-03" and receipts[0]["photo"] == "g.png";
    assert [(l["thing"], l["qty"], l["each"], l["category"]) for l in receipts[0]["lines"]] == [
        ("Milk 1L", 2.0, 1.19, "drink"),
        ("Bread", 1.0, 2.4, "food"),
        ("Dish soap", 1.0, 2.75, "household"),
    ];
}

test "add prints what it kept, and skips a photo kept already" {
    in_new_folder();
    fixed = Fixed(replies=[GREENLEAF]);
    reader = fixed;
    first = ran(["add", photo("g.png", "g")]);
    assert first.status == 0;
    assert "#1  2026-05-03  Greenleaf Market  3 lines  7.53" in first.out;
    assert "Dish soap" in first.out and "household" in first.out;
    again = ran(["add", "g.png"]);
    assert again.status == 0 and "kept already, as receipt #1" in again.out;
    assert fixed.asked == 1 and len(kept()["receipts"]) == 1;
}

test "a wrong photo is refused before anything is sent to the model" {
    in_new_folder();
    fixed = Fixed(replies=[GREENLEAF]);
    reader = fixed;
    with open("notes.txt", "w") as f {
        f.write("milk 1.19");
    }
    with open("huge.png", "wb") as big {
        big.write(b"\x89PNG\r\n\x1a\n" + b"x" * (2 * 1024 * 1024 + 1));
    }
    for args in [
        ["add", "notes.txt"],
        ["add", "huge.png"],
        ["add", "gone.png"],
        ["add", photo("g.png", "g"), "notes.txt"],
    ] {
        r = ran(args);
        assert r.status == 1, " ".join(args);
        assert r.err.startswith("receiptbox: ") and r.err.count("\n") == 1, r.err;
    }
    assert "not a PNG or JPEG" in ran(["add", "notes.txt"]).err;
    assert "larger than the 2 MB" in ran(["add", "huge.png"]).err;
    assert fixed.asked == 0 and not os.path.exists("receiptbox.json");
}

test "a picture that is no receipt keeps nothing" {
    in_new_folder();
    reader = Fixed(
        replies=[{"is_receipt": False, "shop": "", "date": "", "total": 0, "lines": []}]
    );
    r = ran(["add", photo("cat.png", "cat")]);
    assert r.status == 1 and "no shop receipt" in r.err;
    assert not os.path.exists("receiptbox.json");
}

test "when the model can't be used, one line says why and the status is 3" {
    in_new_folder();
    photo("g.png", "g");
    cases = [
        (
            "the model's API answered 401: {\"error\": {\"message\": \"Incorrect API key "
            "provided\"}}",
            "wrong key",
        ),
        (
            "the model's API can't be reached: [Errno 8] nodename nor servname provided",
            "no network",
        ),
        ("read_receipt: the model's reply doesn't fit its result (lines): oops", "did not fit"),
    ];
    for (failure, words) in cases {
        reader = Fixed(failure=failure);
        r = ran(["add", "g.png"]);
        assert r.status == 3, failure;
        assert words in r.err and r.err.count("\n") == 1 and "Traceback" not in r.err, r.err;
    }
    reader = Fixed(replies=[{"shop": "x"}]);
    r = ran(["add", "g.png"]);
    assert r.status == 3 and "did not fit" in r.err, r.err;
    os.environ.pop("OPENAI_API_KEY", None);
    fixed = Fixed(replies=[GREENLEAF]);
    reader = fixed;
    r = ran(["add", "g.png"]);
    assert r.status == 3 and "no API key" in r.err and fixed.asked == 0;
    assert ran(["ask", "hello"]).status == 3;
    assert not os.path.exists("receiptbox.json");
}

test "shops, receipts and spent, in all, by month, by shop and by category" {
    in_new_folder();
    two_receipts();
    shops = ran(["shops"]);
    assert shops.status == 0;
    assert shops.out.splitlines()[1].split() == [
        "Corner",
        "Store",
        "24",
        "1",
        "5.23",
        "2026-05-11",
    ];
    receipts = ran(["receipts"]);
    assert "#1  2026-05-03  Greenleaf Market  7.53" in receipts.out and "Cola 2L" in receipts.out;
    assert ran(["receipts", "--short", "--shop", "corner"]).out.count("\n") == 2;
    assert ran(["spent"]).out == "Spent 12.76 on 2 receipts.\n";
    assert ran(["spent", "--month", "2026-06"]).out == "Spent 0.00 in 2026-06 on 0 receipts.\n";
    by_cat = ran(["spent", "--month", "2026-05", "--by", "category"]).out.splitlines();
    assert by_cat[1].split() == ["drink", "7.61", "2"] and by_cat[-1].split() == ["total", "12.76"];
    by_shop = ran(["spent", "--by", "shop"]).out.splitlines();
    assert by_shop[1].split() == ["Greenleaf", "Market", "7.53", "1"];
}

test "where gives every shop with the lowest and highest price, and a wrong name is status 1" {
    in_new_folder();
    two_receipts();
    r = ran(["where", "milk"]);
    assert r.status == 0;
    lines = r.out.splitlines();
    assert lines[0] == "Milk 1L";
    assert lines[1].split()[:6] == ["Greenleaf", "Market", "lowest", "1.19", "highest", "1.19"];
    assert lines[2].split()[:7] == ["Corner", "Store", "24", "lowest", "1.45", "highest", "1.45"];
    missing = ran(["where", "caviar"]);
    assert missing.status == 1 and "no thing called 'caviar'" in missing.err;
}

test "delete removes the receipt, and only what no other receipt mentions" {
    in_new_folder();
    two_receipts();
    r = ran(["delete", "2"]);
    assert r.status == 0 and "Deleted receipt #2 (Corner Store 24" in r.out;
    assert ran(["shops"]).out.count("\n") == 2;
    assert ran(["where", "cola"]).status == 1;
    assert "Greenleaf Market" in ran(["where", "milk"]).out;
    assert ran(["delete", "2"]).status == 1;
    assert ran(["delete", "two"]).status == 1;
    assert [r["number"] for r in kept()["receipts"]] == [1];
    assert ran(["delete", "#1"]).status == 0;
    assert kept()["receipts"] == [] and kept()["next"] == 3;
}

test "a wrong command line is status 2, and every command explains itself" {
    in_new_folder();
    assert ran([]).status == 2;
    assert ran(["frobnicate"]).status == 2;
    assert ran(["spent", "--by", "colour"]).status == 2;
    bad = ran(["spent", "--month", "May"]);
    assert bad.status == 2 and "YYYY-MM" in bad.err;
    assert ran(["delete"]).status == 2;
    top = ran(["--help"]);
    assert top.status == 0 and "Exit status" in top.out;
    for command in ["add", "shops", "receipts", "spent", "where", "delete", "ask"] {
        h = ran([command, "--help"]);
        assert h.status == 0 and h.out.startswith(f"usage: receiptbox {command}"), command;
    }
}

test "a book that can't be read is status 1, with no traceback" {
    in_new_folder();
    with open("receiptbox.json", "w") as f {
        f.write("{not json");
    }
    r = ran(["shops"]);
    assert r.status == 1 and "can't be read" in r.err and "Traceback" not in r.err;
}

test "ask answers through tools that only read, remembers the chat, and changes nothing" {
    in_new_folder();
    two_receipts();
    with open("receiptbox.json") as f {
        before = f.read();
    }
    scripted = Scripted(tools=TOOLS, conversation=history);
    talker = scripted;
    r = ran(["ask"], stdin="how much on drinks in May?\nand again?\n");
    assert r.status == 0, r.err;
    assert r.out == "Turn 1: you spent 7.61 on drinks.\nTurn 2: you spent 7.61 on drinks.\n";
    assert scripted.heard == ["how much on drinks in May?", "and again?"];
    assert len(history) == 4;
    with open("receiptbox.json") as f {
        assert f.read() == before;
    }
    one = ran(["ask", "how", "much?"]);
    assert one.status == 0 and scripted.heard[-1] == "how much?";
}

test "a model that fails in the chat ends it with status 3" {
    in_new_folder();
    two_receipts();
    talker = Scripted(tools=TOOLS, failure="the model's API can't be reached: timed out");
    r = ran(["ask"], stdin="hello\n");
    assert r.status == 3 and "no network" in r.err and r.err.count("\n") == 1;
}
