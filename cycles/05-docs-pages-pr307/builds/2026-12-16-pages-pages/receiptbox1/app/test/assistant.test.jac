import io;
import os;
import from stdjac { ByCall }

obj Scripted(ByStreams) {
    has history: list[Message],
        tool: str = "",
        args: dict[str, any] = {},
        asked: list[str] = [];

    def stream(call: ByCall) -> Iterator[ByEvent] {
        self.asked.append(str(call.args["question"]));
        assert str(call.args["today"]).count("-") == 2;
        seen = len(self.history);
        self.history.append(Message(role="user", parts=[]));
        if self.tool {
            picked = [t for t in TOOLS if t.name == self.tool][0];
            found = str(picked.call(self.args).value);
            yield ByEvent(kind=ByEventKind.TEXT, text="From the receipts: ");
            yield ByEvent(kind=ByEventKind.TEXT, text=found.split("\n")[0]);
        } else {
            yield ByEvent(kind=ByEventKind.TEXT, text=f"{seen} turns ");
            yield ByEvent(kind=ByEventKind.TEXT, text="before this one.");
        }
        yield ByEvent(kind=ByEventKind.DONE, text="");
    }
}

obj Broken(ByStreams) {
    has message: str;

    def stream(call: ByCall) -> Iterator[ByEvent] {
        yield ByEvent(kind=ByEventKind.TEXT, text="Let me look");
        raise ByError(self.message);
    }
}

def two_receipts {
    add_receipt(
        ReceiptIn(
            shop="Greenleaf Market",
            date="2026-05-03",
            lines=[
                LineIn(
                    thing="Milk 1L",
                    quantity=2.0,
                    unit_price=1.19,
                    price=2.38,
                    category=Category.FOOD,
                ),
                LineIn(
                    thing="Orange juice",
                    quantity=1.0,
                    unit_price=2.99,
                    price=2.99,
                    category=Category.DRINK,
                ),
            ],
        ),
    );
    add_receipt(
        ReceiptIn(
            shop="Corner Store",
            date="2026-05-11",
            lines=[
                LineIn(
                    thing="Milk 1L",
                    quantity=1.0,
                    unit_price=1.45,
                    price=1.45,
                    category=Category.FOOD,
                ),
                LineIn(
                    thing="Cola 2L",
                    quantity=2.0,
                    unit_price=1.89,
                    price=3.78,
                    category=Category.DRINK,
                ),
            ],
        ),
    );
}

test "every tool of the assistant only reads" {
    assert len(TOOLS) == 6;
    for t in TOOLS {
        assert not t.alone, f"{t.name} may change something";
        assert t.doc, f"{t.name} says nothing of itself";
    }
}

test "the tools answer what the commands print" {
    two_receipts();
    assert list_shops() == shops_text();
    assert list_receipts("2026-05") == receipts_text("2026-05");
    assert "Cola 2L" in show_receipt(2);
    assert spending("2026-05", "category").startswith("Spent in 2026-05: 10.60 on 2 receipts");
    assert "drink" in spending("2026-05", "category") and "6.77" in spending("2026-05", "category");
    assert "1.19" in where_bought("milk") and "1.45" in where_bought("milk");
    assert "Cola 2L" in list_things("drink") and "Milk" not in list_things("drink");
}

test "a tool's failure is an exception the model is told of" {
    two_receipts();
    for (picked, args) in [
        ("show_receipt", {"receipt": 9}),
        ("where_bought", {"thing": "caviar"}),
        ("spending", {"month": "May"}),
        ("list_things", {"category": "toys"}),
    ] {
        tool = [t for t in TOOLS if t.name == picked][0];
        try {
            tool.call(args);
            assert False, picked;
        } except Exception {}
    }
}

test "an answer is printed as it comes and uses the tools" {
    two_receipts();
    history: list[Message] = [];
    use_chatter(
        lambda (h: list[Message]) -> Scripted {
            Scripted(history=h, tool="spending", args={"month": "2026-05", "split": "category"})
        },
    );
    said = say("how much did I spend on drinks in May?", history);
    assert said == "From the receipts: Spent in 2026-05: 10.60 on 2 receipts";
}

test "asking changes nothing that is kept" {
    two_receipts();
    before = [(r.number, total_of(r)) for r in all_receipts()];
    things = len([root --> [?:Thing]]);
    for t in TOOLS {
        use_chatter(lambda (h: list[Message]) -> Scripted { Scripted(history=h, tool=t.name) });
        try {
            say("anything", []);
        } except Exception {}
    }
    assert [(r.number, total_of(r)) for r in all_receipts()] == before;
    assert len([root --> [?:Thing]]) == things;
}

test "the chat remembers the conversation until it ends" {
    use_chatter(lambda (h: list[Message]) -> Scripted { Scripted(history=h) });
    history: list[Message] = [];
    assert say("first", history) == "0 turns before this one.";
    assert say("second", history) == "1 turns before this one.";
    assert say("third", history) == "2 turns before this one.";
    assert len(history) == 3;
}

test "the chat reads questions until an empty line or the end" {
    made: list[Scripted] = [];
    def make(h: list[Message]) -> Scripted {
        if not made {
            made.append(Scripted(history=h));
        }
        return made[0];
    }
    use_chatter(make);
    sys.stdin = io.StringIO("where is milk cheapest?\nand bread?\n\nnot asked\n");
    assert chat() == 0;
    assert made[0].asked == ["where is milk cheapest?", "and bread?"];
    assert len(made[0].history) == 2;
}

test "a model that cannot be used in a chat is ModelTrouble, in one line" {
    os.environ["OPENAI_API_KEY"] = "sk-test";
    use_chatter(
        lambda (h: list[Message]) -> Broken {
            Broken(message="the model's API can't be reached: <urlopen error timed out>")
        },
    );
    try {
        say("hello", []);
        assert False, "answered";
    } except ModelTrouble as e {
        assert str(e) == "no network: the model's API can't be reached (<urlopen error timed out>)";
    }
}
