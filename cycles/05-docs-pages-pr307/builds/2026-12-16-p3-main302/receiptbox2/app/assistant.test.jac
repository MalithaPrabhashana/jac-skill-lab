import from stdjac { ByEventKind, ByTool, Message }

def line(thing: str, category: str, quantity: float, unit_price: float) -> LineRow {
    return LineRow(
        thing=thing,
        category=category,
        quantity=quantity,
        unit_price=unit_price,
        amount=round(quantity * unit_price, 2),
    );
}

def stock {
    add_receipt(
        "GREENLEAF MARKET",
        "2026-05-03",
        [
            line("Milk 1L", "food", 2.0, 1.19),
            line("Dish soap", "household", 1.0, 2.75),
            line("Orange juice", "drink", 1.0, 2.99),
        ],
    );
    add_receipt(
        "CORNER STORE 24",
        "2026-05-11",
        [line("Milk 1L", "food", 1.0, 1.45), line("Cola 2L", "drink", 2.0, 1.89)],
    );
    add_receipt("GREENLEAF MARKET", "2026-06-01", [line("Milk 1L", "food", 3.0, 1.09)]);
}

def said(events: list[str]) -> str {
    return "".join(events);
}

test "the tools answer from the kept receipts" {
    stock();
    may = spent("2026-05", "category");
    assert round(may.total, 2) == 13.35;
    assert [(g.label, round(g.spent, 2)) for g in may.groups] == [
        ("drink", 6.77),
        ("food", 3.83),
        ("household", 2.75),
    ];
    assert [p.shop for p in where_bought("milk")[0].shops] == [
        "GREENLEAF MARKET",
        "CORNER STORE 24",
    ];
    assert where_bought("milk")[0].shops[0].lowest == 1.09;
    assert [r.number for r in receipts("2026-06")] == [3];
    assert [ln.thing for ln in receipt(2)] == ["Milk 1L", "Cola 2L"];
    assert receipt(9) == [];
    assert [t.name for t in things("drink")] == ["Cola 2L", "Orange juice"];
    assert [s.receipts for s in shops()] == [1, 2];
    assert len(today()) == 10;
}

test "a tool given a wrong month or split says so" {
    stock();
    for bad in [
        lambda { spent("May") },
        lambda { receipts("2026/05") },
        lambda { spent("", "colour") },
    ] {
        try {
            bad();
            assert False, "no error";
        } except ValueError {}
    }
}

test "the chat streams its answer, looks figures up and remembers the conversation" {
    stock();
    before = book_data();
    s = StandIn(
        turns=[
            [
                Step(tool="spent", args={"month": "2026-05", "split": "category"}),
                Step(text="You spent "),
                Step(text="6.77 on drinks in May."),
            ],
            [Step(tool="where_bought", args={"thing": "milk"}), Step(text="Greenleaf, at 1.09.")],
        ],
    );
    use_stand_in(s);
    history: list[Message] = [];
    first: list[str] = [];
    tools_called: list[str] = [];
    for e in answer("how much did I spend on drinks in May?", history) {
        if e.kind == ByEventKind.TEXT {
            first.append(e.text);
        } elif e.kind == ByEventKind.TOOL_CALL {
            tools_called.append(e.tool);
        }
    }
    assert first == ["You spent ", "6.77 on drinks in May."];
    assert tools_called == ["spent"];
    assert "6.77" in s.results[0] and "drink" in s.results[0];
    assert len(history) == 2;
    second = [
        e.text
        for e in answer("where is milk cheapest?", history)
        if e.kind == ByEventKind.TEXT
    ];
    assert said(second) == "Greenleaf, at 1.09.";
    assert "GREENLEAF MARKET" in s.results[1] and "1.09" in s.results[1];
    assert len(history) == 4;
    assert s.asked[1].args == {"message": "where is milk cheapest?"};
    assert book_data() == before;
}

test "every tool the assistant is given only reads" {
    s = StandIn(turns=[[Step(text="ok")]]);
    use_stand_in(s);
    history: list[Message] = [];
    for e in answer("hello", history) {}
    names = sorted([t.name for t in s.tools]);
    assert names == ["receipt", "receipts", "shops", "spent", "things", "today", "where_bought"];
    assert all([not t.alone for t in s.tools]);
}
