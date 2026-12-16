import json;
import os;
import from stdjac { ByCall }
import from llm.contract { Part, PartKind }

obj Scripted(ByStreams) {
    has tools: list[ByTool] = [],
        conversation: list[Message] = [],
        failure: str = "",
        seen: list[int] = [];

    def tool(name: str) -> ByTool {
        return [t for t in self.tools if t.name == name][0];
    }

    def stream(call: ByCall) -> Iterator[ByEvent] {
        self.seen.append(len(self.conversation));
        if self.failure {
            yield ByEvent(kind=ByEventKind.TEXT, text="Let me ");
            raise ByError(self.failure);
        }
        message = str(call.args["message"]);
        said = "";
        if "drink" in message {
            args: dict[str, any] = {"month": "2026-05", "group": "category"};
            yield ByEvent(kind=ByEventKind.TOOL_CALL, tool="get_spent", args=args);
            spent = self.tool("get_spent").call(args).value;
            drink = [s["spent"] for s in spent["shares"] if s["name"] == "drink"][0];
            said = f"You spent {drink:.2f} on drinks in May.";
        } elif "cheapest" in message {
            where_args: dict[str, any] = {"thing": "milk"};
            yield ByEvent(kind=ByEventKind.TOOL_CALL, tool="get_where", args=where_args);
            found = self.tool("get_where").call(where_args).value;
            best = found[0]["shops"][0];
            said = f"Milk is cheapest at {best['shop']}, {best['lowest']:.2f}.";
        } else {
            said = f"Earlier you asked {len(self.conversation) // 2} questions.";
        }
        for word in said.split(" ") {
            yield ByEvent(kind=ByEventKind.TEXT, text=word + " ");
        }
        self.conversation.append(
            Message(role="user", parts=[Part(kind=PartKind.TEXT, text=message)])
        );
        self.conversation.append(
            Message(role="assistant", parts=[Part(kind=PartKind.TEXT, text=said)])
        );
        yield ByEvent(kind=ByEventKind.DONE, text=said);
    }
}

def fill {
    add_receipt(
        Reading(
            shop="Greenleaf Market",
            date="2026-05-03",
            lines=[
                ReadLine(thing="milk", qty=2.0, price=2.38, category=Category.DRINK),
                ReadLine(thing="bread", qty=1.0, price=2.4, category=Category.FOOD),
            ],
        ),
    );
    add_receipt(
        Reading(
            shop="Corner Store",
            date="2026-05-11",
            lines=[
                ReadLine(thing="milk", qty=1.0, price=1.45, category=Category.DRINK),
                ReadLine(thing="cola", qty=2.0, price=3.78, category=Category.DRINK),
            ],
        ),
    );
    add_receipt(
        Reading(
            shop="Greenleaf Market",
            date="2026-06-01",
            lines=[ReadLine(thing="milk", qty=3.0, price=3.27, category=Category.DRINK)],
        ),
    );
}

def snapshot -> str {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "snapshot.json");
    save_box(path);
    with open(path) as f {
        return f.read();
    }
}

def lines_of(said: list[str]) -> Callable[[str], str] {
    return lambda (prompt: str) -> str {
        if not said {
            raise EOFError();
        }
        return said.pop(0);
    };
}

with entry {
    os.environ["OPENAI_API_KEY"] = "sk-test";
    os.environ.pop("JAC_LLM_KEY", None);
    os.environ.pop("JAC_LLM_ADDRESS", None);
}

test "every tool only reads, and the compiler holds it to that" {
    assert len(TOOLS) == 7;
    assert all([not t.alone for t in TOOLS]);
}

test "the tools answer from what is kept, and change nothing" {
    fill();
    before = snapshot();
    calls: list[tuple[str, dict[str, any]]] = [
        ("get_today", {}),
        ("get_shops", {}),
        ("get_receipts", {"month": "2026-05"}),
        ("get_receipt_lines", {"receipt": 2}),
        ("get_receipt_lines", {"receipt": 99}),
        ("get_spent", {"month": "", "group": "shop"}),
        ("get_where", {"thing": "milk"}),
        ("get_things", {}),
    ];
    answers: dict[str, any] = {};
    for (name, args) in calls {
        tool = [t for t in TOOLS if t.name == name][0];
        answers[name + json.dumps(args)] = tool.call(args).value;
    }
    assert snapshot() == before;
    assert len(answers['get_receipts{"month": "2026-05"}']) == 2;
    assert [l["thing"] for l in answers['get_receipt_lines{"receipt": 2}']] == ["milk", "cola"];
    assert answers['get_receipt_lines{"receipt": 99}'] == [];
    assert answers['get_spent{"month": "", "group": "shop"}']["total"] == 13.28;
    milk = answers['get_where{"thing": "milk"}'][0]["shops"];
    assert [(p["shop"], p["lowest"], p["highest"]) for p in milk] == [
        ("Greenleaf Market", 1.09, 1.19),
        ("Corner Store", 1.45, 1.45),
    ];
}

test "an answer is streamed in pieces and the chat remembers its turns" {
    fill();
    scripted = Scripted(tools=TOOLS, conversation=history);
    talker = scripted;
    assert talk("how much did I spend on drinks in May?").strip()
        == "You spent 7.61 on drinks in May.";
    assert talk("where is milk cheapest?").strip() == "Milk is cheapest at Greenleaf Market, 1.09.";
    assert talk("what did I ask?").strip() == "Earlier you asked 2 questions.";
    assert scripted.seen == [0, 2, 4];
    assert len(history) == 6;
}

test "the chat ends on an empty line, quit, or the end of input" {
    fill();
    scripted = Scripted(tools=TOOLS, conversation=history);
    talker = scripted;
    run_chat(lines_of(["where is milk cheapest?", "quit", "never asked"]));
    assert scripted.seen == [0];
    run_chat(lines_of(["where is milk cheapest?", ""]));
    assert scripted.seen == [0, 2];
    run_chat(lines_of(["where is milk cheapest?"]));
    assert scripted.seen == [0, 2, 4];
}

test "a model that fails in the chat is said in one line" {
    talker = Scripted(
        tools=TOOLS,
        conversation=history,
        failure="the model's API answered 401: {\n \"error\": \"bad key\"\n}",
    );
    try {
        run_chat(lines_of(["hello"]));
        assert False, "no ModelUnusable";
    } except ModelUnusable as e {
        assert str(e) == "a wrong API key: the model's API refused OPENAI_API_KEY";
    }
    assert history == [];
}

test "no key ends the chat before it starts" {
    scripted = Scripted(tools=TOOLS, conversation=history);
    talker = scripted;
    del os.environ["OPENAI_API_KEY"];
    try {
        run_chat(lines_of(["hello"]));
        assert False, "no ModelUnusable";
    } except ModelUnusable as e {
        assert str(e) == "no API key: set OPENAI_API_KEY";
    }
    assert scripted.seen == [];
}
