import from stdjac { ByCall, ByError, ByEvent, ByEventKind, ByStreams, ByTool, Message }

obj Scripted(ByStreams) {
    has tools: list[ByTool] = [],
        conversation: list[Message] = [],
        heard: list[str] = [],
        failure: str = "";

    def stream(call: ByCall) -> Iterator[ByEvent] {
        if self.failure != "" {
            raise ByError(self.failure);
        }
        said = str(call.args["message"]);
        self.heard.append(said);
        named = {t.name: t for t in self.tools};
        result = named["total_spent"].call({"month": "2026-05", "split": "category"}).value;
        drinks = [row["spent"] for row in result["rows"] if row["name"] == "drink"];
        yield ByEvent(kind=ByEventKind.TOOL_CALL, tool="total_spent");
        for piece in ["On drinks ", "in May: ", f"{drinks[0]:.2f}", f" (turn {len(self.heard)})"] {
            yield ByEvent(kind=ByEventKind.TEXT, text=piece);
        }
        yield ByEvent(kind=ByEventKind.DONE, text="");
    }
}

def stock {
    clear_box();
    keep_receipt(
        "Greenleaf Market",
        "2026-05-03",
        [("Milk 1L", 2.0, 119, "food"), ("Orange juice", 1.0, 299, "drink")],
    );
    keep_receipt(
        "Corner Store 24",
        "2026-05-11",
        [("Milk 1L", 1.0, 145, "food"), ("Cola 2L", 2.0, 189, "drink")],
    );
    keep_receipt("Greenleaf Market", "2026-06-01", [("Milk 1L", 3.0, 109, "food")]);
}

test "every tool of the assistant only reads" {
    assert len(TOOLS) == 7;
    assert all([not t.alone for t in TOOLS]);
}

test "the tools answer from the kept receipts" {
    stock();
    assert [s.name for s in list_shops()] == ["Corner Store 24", "Greenleaf Market"];
    assert [r.number for r in list_receipts("2026-05")] == [1, 2];
    assert [l.thing for l in list_lines(2)] == ["Milk 1L", "Cola 2L"];
    assert total_spent("2026-05", "category").rows[0].name == "drink";
    cheapest = where_bought("Milk 1L").shops[0];
    assert (cheapest.shop, cheapest.lowest) == ("Greenleaf Market", 1.09);
    assert len(today()) == 10;
}

test "a tool asked for what is not there fails, and the box is unchanged" {
    stock();
    named = {t.name: t for t in TOOLS};
    try {
        named["where_bought"].call({"thing": "Butter"});
        assert False;
    } except NotFound {}
    assert len(list_receipts("")) == 3;
}

test "the answer comes in pieces as it is written, turn after turn" {
    stock();
    scripted = Scripted(tools=TOOLS);
    talker = scripted;
    start_chat();
    pieces = [p for p in reply("how much did I spend on drinks in May?")];
    assert pieces == ["On drinks ", "in May: ", "6.77", " (turn 1)"];
    assert "".join(reply("and again?")).endswith("(turn 2)");
    assert scripted.heard == ["how much did I spend on drinks in May?", "and again?"];
    assert len(list_receipts("")) == 3;
}

test "a model failure in the chat is one line" {
    talker = Scripted(failure="the model's API can't be reached: <urlopen error timed out>");
    try {
        for p in reply("hello") {
            assert False;
        }
        assert False;
    } except ModelFailed as e {
        assert "no network" in str(e);
    }
}
