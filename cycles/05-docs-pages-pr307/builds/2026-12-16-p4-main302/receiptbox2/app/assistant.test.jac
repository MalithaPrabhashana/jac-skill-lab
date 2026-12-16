import os;
import sqlite3;

def db_path(name: str) -> str {
    path = os.path.join(os.environ.get("NEOJAC_TEST_DIR", "."), name + ".db");
    if os.path.exists(path) {
        os.remove(path);
    }
    return path;
}

def bought(thing: str, qty: float, unit: float, category: Category) -> ReadLine {
    return ReadLine(
        thing=thing, qty=qty, unit_price=unit, total=round(qty * unit, 2), category=category
    );
}

def filled(name: str) -> str {
    path = db_path(name);
    s = open_store(path);
    s.add(
        ReadReceipt(
            shop="Greenleaf Market",
            date="2026-05-03",
            lines=[
                bought("Milk 1L", 2, 1.19, Category.FOOD),
                bought("Orange juice", 1, 2.99, Category.DRINK),
            ],
        ),
    );
    s.add(
        ReadReceipt(
            shop="Corner Store 24",
            date="2026-05-11",
            lines=[
                bought("Milk 1L", 1, 1.45, Category.FOOD),
                bought("Cola 2L", 2, 1.89, Category.DRINK),
            ],
        ),
    );
    s.add(
        ReadReceipt(
            shop="Greenleaf Market",
            date="2026-06-01",
            lines=[
                bought("Milk 1L", 3, 1.09, Category.FOOD),
                bought("Laundry liquid", 1, 6.99, Category.HOUSEHOLD),
            ],
        ),
    );
    s.close();
    return path;
}

def pieces(texts: list[str]) -> Iterator[ByEvent] {
    for t in texts {
        yield ByEvent(kind=ByEventKind.TEXT, text=t);
    }
    yield ByEvent(kind=ByEventKind.DONE, text="".join(texts));
}

def cut_off -> Iterator[ByEvent] {
    yield ByEvent(kind=ByEventKind.TEXT, text="You spent ");
    raise ByError("the model's API can't be reached: <urlopen error timed out>");
}

test "every tool the assistant has only reads" {
    assert len(TOOLS) == 5;
    for t in TOOLS {
        assert not t.alone, f"{t.name} may change something";
        assert t.doc != "", f"{t.name} has no sem";
    }
    assert sorted([t.name for t in TOOLS]) == [
        "list_receipts",
        "list_shops",
        "prices",
        "purchases",
        "spending",
    ];
}

test "the assistant's store cannot be written" {
    s = open_store(filled("readonly"), readonly=True);
    try {
        s.delete(1);
        assert False, "a read-only store deleted a receipt";
    } except sqlite3.OperationalError as e {
        assert "readonly" in str(e);
    }
    assert len(s.receipts()) == 3;
}

test "the tools answer from the kept receipts" {
    kept = open_store(filled("tools"), readonly=True);
    assert [(s.name, s.receipts, s.spent) for s in list_shops()] == [
        ("Corner Store 24", 1, 5.23),
        ("Greenleaf Market", 2, 15.63),
    ];
    assert [r.receipt for r in list_receipts()] == [1, 2, 3];
    drinks = [d for d in spending("2026-05", "category") if d.key == "drink"];
    assert drinks[0].amount == 6.77;
    assert spending()[0].amount == 20.86;
    assert [(p.shop, p.lowest, p.highest) for p in prices("milk")[0].shops] == [
        ("Greenleaf Market", 1.09, 1.19),
        ("Corner Store 24", 1.45, 1.45),
    ];
    assert [b.thing for b in purchases(month="2026-05", category="drink")] == [
        "Orange juice",
        "Cola 2L",
    ];
    assert [b.total for b in purchases(shop="corner", thing="cola")] == [3.78];
    assert len(purchases(receipt=3)) == 2;
    try {
        spending("", "day");
        assert False, "split by day was taken";
    } except ValueError {}
}

test "a tool is told about a thing never bought" {
    kept = open_store(filled("never"), readonly=True);
    try {
        prices("caviar");
        assert False, "caviar was found";
    } except NotFound {}
}

test "the model is told today's date and the kept months" {
    kept = open_store(filled("context"), readonly=True);
    assert context_now("2026-12-16")
        == "Today is 2026-12-16. The kept receipts are from these months: 2026-05, 2026-06.";
}

test "an answer is printed as it comes and given back whole" {
    assert answer_turn(pieces(["Milk is ", "cheapest at ", "Greenleaf Market."]))
        == "Milk is cheapest at Greenleaf Market.";
}

test "a model failing during an answer is named by its cause" {
    try {
        answer_turn(cut_off());
        assert False, "the failure was lost";
    } except ModelUnusable as e {
        assert e.why.startswith("no network");
    }
}

test "a tool call is shown with what it was asked" {
    e = ByEvent(
        kind=ByEventKind.TOOL_CALL, tool="spending", args={"month": "2026-05", "split": ""}
    );
    assert tool_note(e) == "[spending: month 2026-05]";
    assert tool_note(ByEvent(kind=ByEventKind.TOOL_CALL, tool="list_shops", args={}))
        == "[list_shops]";
}
