import from stdjac { ByCall, ByEnd }

obj Step {
    has tool: str = "",
        args: dict[str, any] = {},
        text: str = "";
}

obj Script(ByStreams) {
    has tools: list[ByTool] = [],
        conversation: list[Message] = [],
        steps: list[Step] = [],
        seen: list[int] = [],
        results: list[str] = [],
        fail: str = "";

    def stream(call: ByCall) -> Iterator[ByEvent] {
        self.seen.append(len(self.conversation));
        if self.fail {
            yield ByEvent(kind=ByEventKind.TEXT, text="Let me ");
            raise ByError(self.fail);
        }
        said = "";
        for step in self.steps {
            if step.tool {
                tool = [t for t in self.tools if t.name == step.tool][0];
                yield ByEvent(kind=ByEventKind.TOOL_CALL, tool=tool.name, args=step.args);
                got = str(tool.call(step.args).value);
                self.results.append(got);
                yield ByEvent(kind=ByEventKind.TOOL_RESULT, tool=tool.name, result=got);
            } else {
                said += step.text;
                yield ByEvent(kind=ByEventKind.TEXT, text=step.text);
            }
        }
        self.conversation.append(Message(role="user", parts=[]));
        self.conversation.append(Message(role="assistant", parts=[]));
        yield ByEvent(kind=ByEventKind.DONE, text=said, ended=ByEnd.ANSWERED);
    }
}

glob SCRIPT: Script = Script();

def scripted(tools: list[ByTool], conversation: list[Message]) -> dyn ByStreams {
    SCRIPT.tools = tools;
    SCRIPT.conversation = conversation;
    return SCRIPT;
}

def bought(thing: str, qty: float, unit: float, category: Category) -> Bought {
    return Bought(thing=thing, qty=qty, unit_price=unit, amount=qty * unit, category=category);
}

def stock {
    add_receipt(
        ReadReceipt(
            shop="Greenleaf Market",
            date="2026-05-03",
            lines=[
                bought("Milk 1L", 2.0, 1.19, Category.FOOD),
                bought("Orange juice", 1.0, 2.99, Category.DRINK),
            ],
        ),
    );
    add_receipt(
        ReadReceipt(
            shop="Corner Store 24",
            date="2026-05-11",
            lines=[
                bought("Milk 1L", 1.0, 1.45, Category.FOOD),
                bought("Cola 2L", 2.0, 1.89, Category.DRINK),
            ],
        ),
    );
    add_receipt(
        ReadReceipt(
            shop="Greenleaf Market",
            date="2026-06-01",
            lines=[bought("Coffee beans", 1.0, 8.50, Category.DRINK)],
        ),
    );
}

test "the tools read spending as the commands do" {
    stock();
    assert "Spent in 2026-05, by category:" in spending("2026-05", "category");
    assert "drink: 6.77" in spending("2026-05", "category");
    assert spending() == "Spent over all receipts: 19.10";
    assert "Greenleaf Market: 2 receipts, 13.87 spent" in list_shops();
    assert "Milk 1L at Greenleaf Market: lowest 1.19" in where_bought("milk");
    assert "nothing called 'caviar'" in where_bought("caviar");
    assert "Receipt #3, 2026-06-01, Greenleaf Market" in list_receipts();
    assert "Receipt #3" not in list_receipts("2026-05");
    assert "group is" in spending("", "colour");
}

test "every tool the assistant has only reads" {
    assert len(TOOLS) == 5;
    for t in TOOLS {
        assert not t.alone, f"{t.name} is not declared @reads";
    }
}

test "the assistant answers through a tool and remembers the chat" {
    stock();
    SCRIPT.steps = [
        Step(tool="spending", args={"month": "2026-05", "group": "category"}),
        Step(text="You spent "),
        Step(text="6.77 on drinks in May."),
    ];
    STANDIN = scripted;
    history: list[Message] = [];
    said = say("how much did I spend on drinks in May?", history, False);
    assert said == "You spent 6.77 on drinks in May.";
    assert "drink: 6.77" in SCRIPT.results[0];
    SCRIPT.steps = [
        Step(tool="where_bought", args={"thing": "milk"}),
        Step(text="Greenleaf Market."),
    ];
    say("where is milk cheapest?", history, False);
    assert SCRIPT.seen == [0, 2], f"the second question saw {SCRIPT.seen}";
    assert len(history) == 4;
    assert SCRIPT.results[1].startswith("Milk 1L at Greenleaf Market: lowest 1.19");
    assert len(receipts()) == 3;
}

test "a model that fails mid-answer is the model's problem" {
    SCRIPT.fail = "the model's API can't be reached: <urlopen error [Errno 8] nodename nor "
        "servname provided>";
    STANDIN = scripted;
    try {
        say("hello", [], False);
        assert False, "no error";
    } except ModelProblem as e {
        assert "no network" in str(e), str(e);
    }
}
