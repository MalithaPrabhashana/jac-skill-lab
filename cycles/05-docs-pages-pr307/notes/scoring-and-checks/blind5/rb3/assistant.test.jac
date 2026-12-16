import io;
import from stdjac { ByCall }

obj Scripted(ByStreams) {
    has tools: list[ByTool] = [],
        asked: list[str] = [],
        dates: list[str] = [];

    def stream(call: ByCall) -> Iterator[ByEvent] {
        question = str(call.args["question"]);
        self.asked.append(question);
        self.dates.append(str(call.args["today"]));
        args: dict[str, any] = {"month": "2026-05", "group": "category"};
        yield ByEvent(kind=ByEventKind.TOOL_CALL, tool="spending", args=args, call_id="c1");
        used = [t for t in self.tools if t.name == "spending"][0];
        result = str(used.call(args).value);
        yield ByEvent(kind=ByEventKind.TOOL_RESULT, tool="spending", call_id="c1", result=result);
        drink = [ln for ln in result.split("\n") if ln.startswith("drink")][0];
        for piece in ["In May you spent ", drink.split(": ")[1], " on drinks."] {
            yield ByEvent(kind=ByEventKind.TEXT, text=piece);
        }
        yield ByEvent(kind=ByEventKind.DONE, text="");
    }
}

obj Broken(ByStreams) {
    def stream(call: ByCall) -> Iterator[ByEvent] {
        yield ByEvent(kind=ByEventKind.TEXT, text="Let me ");
        raise ByError("the model's API can't be reached: <urlopen error timed out>");
    }
}

def two_receipts {
    add_receipt(
        "Greenleaf Market",
        "2026-05-03",
        [
            Bought(thing="Milk 1L", qty=2.0, price=119, amount=238, category=Category.FOOD),
            Bought(thing="Orange juice", qty=1.0, price=299, amount=299, category=Category.DRINK),
        ],
    );
    add_receipt(
        "Corner Store 24",
        "2026-05-11",
        [
            Bought(thing="Milk 1L", qty=1.0, price=145, amount=145, category=Category.FOOD),
            Bought(thing="Cola 2L", qty=2.0, price=189, amount=378, category=Category.DRINK),
        ],
    );
}

def lines_of(text: str) -> Iterator[str] {
    for line in text.split("\n") {
        yield line;
    }
}

def captured(questions: str) -> tuple[int, str, str] {
    (out, err) = (io.StringIO(), io.StringIO());
    (old_out, old_err) = (sys.stdout, sys.stderr);
    sys.stdout = out;
    sys.stderr = err;
    try {
        status = chat(lines_of(questions));
    } finally {
        sys.stdout = old_out;
        sys.stderr = old_err;
    }
    return (status, out.getvalue(), err.getvalue());
}

test "every tool only reads" {
    assert len(TOOLS) == 6;
    assert all([not t.alone for t in TOOLS]);
    assert all([t.doc != "" for t in TOOLS]);
}

test "the tools answer from the receipts kept" {
    two_receipts();
    assert spending() == "Spent: 10.60";
    assert spending(month="2026-05", group="category")
        == "drink: 6.77\nfood: 3.83\ntotal in 2026-05: 10.60";
    assert spending(month="2026-06") == "Spent in 2026-06: 0.00";
    assert "lowest 1.19" in prices("milk");
    assert prices("milk").index("Greenleaf") < prices("milk").index("Corner");
    assert "receipt 2, 2026-05-11, Corner Store 24: Cola 2L (drink), 2 x 1.89 = 3.78"
        == find_lines(category="drink", shop="corner");
    assert list_shops()
        == "Corner Store 24: 1 receipts, 5.23 spent\nGreenleaf Market: 1 receipts, 5.37 spent";
    assert "receipt 1: 2026-05-03, Greenleaf Market, 2 items, total 5.37" in list_receipts();
    assert "Cola 2L (drink): on 1 lines" in list_things();
}

test "the tools say what is wrong in place of failing" {
    two_receipts();
    assert "nothing called 'caviar'" in prices("caviar");
    assert "write it YYYY-MM" in spending(month="May");
    assert "'shop', 'category'" in spending(group="day");
    assert find_lines(thing="caviar") == "No lines match.";
}

test "the tools change nothing" {
    two_receipts();
    before = (receipt_rows(), shop_rows(), thing_rows(), line_rows());
    for t in TOOLS {
        t.call({"thing": "milk"} if t.name == "prices" else {});
    }
    prices("milk");
    prices("nothing");
    find_lines(month="2026-05", shop="green", category="food", thing="milk");
    assert (receipt_rows(), shop_rows(), thing_rows(), line_rows()) == before;
}

test "the chat answers through the tools and prints the answer as it comes" {
    two_receipts();
    stand_in = Scripted(tools=TOOLS);
    use_talker(stand_in);
    (status, out, err) = captured("how much did I spend on drinks in May?\n\nand again?\n");
    assert status == 0;
    assert err == "";
    assert stand_in.asked == ["how much did I spend on drinks in May?", "and again?"];
    assert stand_in.dates[0] == date.today().isoformat();
    assert "you> how much did I spend on drinks in May?" in out;
    assert "(looking at spending month=2026-05, group=category)" in out;
    assert out.count("In May you spent 6.77 on drinks.\n") == 2;
}

test "quit ends the chat" {
    stand_in = Scripted(tools=TOOLS);
    use_talker(stand_in);
    two_receipts();
    (status, _, _) = captured("first\nquit\nnever asked\n");
    assert status == 0;
    assert stand_in.asked == ["first"];
}

test "a model that fails ends the chat with status 3 and one line" {
    use_talker(Broken());
    (status, out, err) = captured("hello\nagain\n");
    assert status == 3;
    assert "Let me" in out;
    assert err == "receiptbox: the model can't be reached: no network, or the server is down\n";
}
