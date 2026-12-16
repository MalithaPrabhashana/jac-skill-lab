import from stdjac { ByCall }
import from llm.contract { Part, PartKind }

obj Scripted(ByStreams) {
    has tool: str = "",
        args: dict[str, any] = {},
        failure: str = "",
        conversation: list[Message] = [],
        seen: list[int] = [],
        questions: list[str] = [],
        results: list[any] = [];

    def stream(call: ByCall) -> Iterator[ByEvent] {
        self.seen.append(len(self.conversation));
        self.questions.append(str(call.args["question"]));
        assert len(str(call.args["today"])) == 10;
        yield ByEvent(kind=ByEventKind.TEXT, text="Looking. ");
        if self.failure {
            raise ByError(self.failure);
        }
        said = "Done.";
        for t in TOOLS {
            if t.name == self.tool {
                got = t.call(self.args).value;
                self.results.append(got);
                said = f"It was {got['total']}."
                    if isinstance(got, dict) and "total" in got
                    else "Found it.";
            }
        }
        yield ByEvent(kind=ByEventKind.TEXT, text=said);
        self.conversation.append(
            Message(role="user", parts=[Part(kind=PartKind.TEXT, text=str(call.args["question"]))])
        );
        self.conversation.append(
            Message(role="assistant", parts=[Part(kind=PartKind.TEXT, text=said)])
        );
        yield ByEvent(kind=ByEventKind.DONE, text="Looking. " + said);
    }
}

glob script: Scripted = Scripted();

glob printed: list[str] = [];

def scripted(conversation: list[Message]) -> dyn ByStreams {
    script.conversation = conversation;
    return script;
}

def heard(text: str) {
    printed.append(text);
}

def kept_by_hand {
    add_receipt(
        "Greenleaf Market",
        "2026-05-03",
        [
            Bought(thing="Milk 1L", category=Category.FOOD, qty=2.0, price=119, amount=238),
            Bought(thing="Orange juice", category=Category.DRINK, qty=1.0, price=299, amount=299),
        ],
    );
    add_receipt(
        "Corner Store 24",
        "2026-05-11",
        [Bought(thing="Cola 2L", category=Category.DRINK, qty=2.0, price=189, amount=378)],
    );
    add_receipt(
        "Corner Store 24",
        "2026-06-02",
        [Bought(thing="Cola 2L", category=Category.DRINK, qty=1.0, price=199, amount=199)],
    );
}

def snapshot -> list[str] {
    rows = [str(r) for r in receipt_rows()];
    rows.extend([str(t) for t in thing_rows()]);
    rows.extend([str(s) for s in shop_rows()]);
    return rows;
}

test "every tool the assistant has only reads" {
    assert len(TOOLS) == 6;
    for t in TOOLS {
        assert not t.alone, f"{t.name} may change something";
    }
}

test "the answer is printed as it is written, through a tool" {
    kept_by_hand();
    script.tool = "spent";
    script.args = {"month": "2026-05", "split_by": "category"};
    stand_in = scripted;
    turns = chat(iter(["how much did I spend on drinks in May?"]), heard);
    assert turns == 1;
    assert printed == ["receiptbox> ", "Looking. ", "It was 9.15.", "\n"];
    got = script.results[0];
    assert got["groups"] == [{"name": "drink", "spent": 6.77}, {"name": "food", "spent": 2.38}];
}

test "where a thing is cheapest is a tool's answer" {
    kept_by_hand();
    found = prices("cola");
    assert [(p.shop, p.lowest, p.highest, p.times) for p in found[0].shops] == [
        ("Corner Store 24", 1.89, 1.99, 2),
    ];
    assert spent("2026-06").total == 1.99;
    assert [r.receipt for r in list_receipts("2026-05")] == [1, 2];
    detail = receipt_lines(1);
    assert detail is not None and [l.thing for l in detail.lines] == ["Milk 1L", "Orange juice"];
    assert receipt_lines(9) is None;
    assert [t.thing for t in list_things()] == ["Cola 2L", "Milk 1L", "Orange juice"];
    assert [s.shop for s in list_shops()] == ["Corner Store 24", "Greenleaf Market"];
}

test "the chat remembers what was said until it ends" {
    kept_by_hand();
    stand_in = scripted;
    turns = chat(
        iter(["where is milk cheapest?", "  ", "and cola?", "exit", "never asked"]), heard
    );
    assert turns == 2;
    assert script.questions == ["where is milk cheapest?", "and cola?"];
    assert script.seen == [0, 2];
}

test "a chat changes no receipt, whatever the tools are asked" {
    kept_by_hand();
    before = snapshot();
    tries: list[dict[str, any]] = [
        {},
        {"month": "2026-05", "split_by": "shop"},
        {"receipt": 1},
        {"thing": "milk"},
    ];
    for t in TOOLS {
        for args in tries {
            try {
                t.call(args);
            } except Exception {}
        }
    }
    assert snapshot() == before;
}

test "a model that fails mid-answer ends the chat with one line" {
    script.failure = "the model's API can't be reached: timed out";
    stand_in = scripted;
    try {
        chat(iter(["total?", "and again?"]), heard);
        assert False, "no ModelTrouble";
    } except ModelTrouble as e {
        assert str(e).startswith("the model can't be reached");
        assert "\n" not in str(e);
    }
    assert printed == ["receiptbox> ", "Looking. ", "\n"];
    assert len(script.seen) == 1;
}
