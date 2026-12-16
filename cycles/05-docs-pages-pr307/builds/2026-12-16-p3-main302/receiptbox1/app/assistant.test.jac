import io;
import json;
import os;
import sys;
import tempfile;
import from stdjac { ByCall, ByEnd, ByStreams }

glob SEEN: list[int] = [],
     SAID: list[str] = [];

obj Scripted(ByStreams) {
    has tools: list[ByTool] = [],
        history: list[Message] = [];

    def tool(name: str) -> ByTool {
        return [t for t in self.tools if t.name == name][0];
    }

    def stream(call: ByCall) -> Iterator[ByEvent] {
        message = str(call.args["message"]);
        SEEN.append(len(self.history));
        name = "prices_of";
        args: dict[str, any] = {"thing": "milk"};
        if "drinks" in message {
            name = "spent_on";
            args = {"month": "2026-05", "group": "category"};
        }
        yield ByEvent(kind=ByEventKind.TOOL_CALL, tool=name, args=args, call_id="c1");
        value = self.tool(name).call(args).value;
        yield ByEvent(
            kind=ByEventKind.TOOL_RESULT, tool=name, call_id="c1", result=json.dumps(value)
        );
        said = "";
        if name == "spent_on" {
            drink = [p["amount"] for p in value["parts"] if p["name"] == "drink"][0];
            said = f"You spent {drink:.2f} on drinks in May.";
        } elif "dearest" in message and not self.history {
            said = "Which thing do you mean?";
        } elif "dearest" in message {
            said = f"It was dearest at {value[0]['shops'][-1]['shop']}.";
        } else {
            said = f"Milk is cheapest at {value[0]['shops'][0]['shop']}.";
        }
        for word in said.split(" ") {
            yield ByEvent(kind=ByEventKind.TEXT, text=word + " ");
        }
        self.history.append(Message(role="user", parts=[]));
        self.history.append(Message(role="assistant", parts=[]));
        SAID.append(said);
        yield ByEvent(kind=ByEventKind.DONE, text=said, ended=ByEnd.ANSWERED);
    }
}

def scripted(message: str, today: str, history: list[Message]) -> Iterator[ByEvent] by Scripted(
    tools=TOOLS, history=history
);

obj Broken(ByStreams) {
    def stream(call: ByCall) -> Iterator[ByEvent] {
        yield ByEvent(kind=ByEventKind.TEXT, text="Let me look");
        raise ByError(
            "the model's API can't be reached: <urlopen error [Errno 51] Network is unreachable>"
        );
    }
}

def broken(message: str, today: str, history: list[Message]) -> Iterator[ByEvent] by Broken();

def kept_book {
    book = open_book(os.path.join(tempfile.mkdtemp(), "receiptbox.json"));
    add_receipt(
        book,
        ReceiptRead(
            shop="Greenleaf Market",
            date="2026-05-03",
            lines=[
                LineRead(
                    thing="Milk 1L",
                    quantity=2.0,
                    unit_price=1.19,
                    amount=2.38,
                    category=Category.DRINK,
                ),
                LineRead(
                    thing="Orange juice",
                    quantity=1.0,
                    unit_price=2.99,
                    amount=2.99,
                    category=Category.DRINK,
                ),
                LineRead(
                    thing="Bread", quantity=1.0, unit_price=2.4, amount=2.4, category=Category.FOOD
                ),
            ],
        ),
    );
    add_receipt(
        book,
        ReceiptRead(
            shop="Corner Store 24",
            date="2026-05-11",
            lines=[
                LineRead(
                    thing="Milk 1L",
                    quantity=1.0,
                    unit_price=1.45,
                    amount=1.45,
                    category=Category.DRINK,
                ),
            ],
        ),
    );
}

def standing_in {
    SEEN.clear();
    SAID.clear();
    ASK = scripted;
}

test "every tool of the assistant only reads" {
    assert len(TOOLS) == 6;
    assert all([not t.alone for t in TOOLS]);
    assert sorted([t.name for t in TOOLS]) == [
        "list_receipts",
        "list_shops",
        "list_things",
        "prices_of",
        "show_receipt",
        "spent_on",
    ];
    assert all([t.doc != "" for t in TOOLS]);
}

test "the tools give what the plain commands give" {
    kept_book();
    by_name = {t.name: t for t in TOOLS};
    may = by_name["spent_on"].call({"month": "2026-05", "group": "category"}).value;
    assert may["total"] == 9.22 and may["receipts"] == 2;
    assert {p["name"]: p["amount"] for p in may["parts"]} == {"drink": 6.82, "food": 2.4};
    milk = by_name["prices_of"].call({"thing": "milk"}).value;
    assert [s["shop"] for s in milk[0]["shops"]] == ["Greenleaf Market", "Corner Store 24"];
    assert by_name["show_receipt"].call({"number": 9}).value is None;
    assert len(by_name["show_receipt"].call({"number": 1}).value["lines"]) == 3;
    assert [s["name"] for s in by_name["list_shops"].call({}).value] == [
        "Corner Store 24",
        "Greenleaf Market",
    ];
    assert len(by_name["list_receipts"].call({"month": "2026-05"}).value) == 2;
    assert by_name["list_things"].call({}).value == ["Bread", "Milk 1L", "Orange juice"];
}

test "an answer is put together from the pieces as they come" {
    kept_book();
    standing_in();
    history: list[Message] = [];
    said = answer("how much did I spend on drinks in May?", history);
    assert said == "You spent 6.82 on drinks in May. ";
    assert len(history) == 2;
}

test "the chat remembers the conversation until it ends, and changes nothing" {
    kept_book();
    standing_in();
    before = receipt_summaries();
    kept_stdin = sys.stdin;
    sys.stdin = io.StringIO(
        "where is milk cheapest?\nand where was it dearest?\nquit\nnever asked\n"
    );
    try {
        chat();
    } finally {
        sys.stdin = kept_stdin;
    }
    assert SEEN == [0, 2];
    assert SAID == ["Milk is cheapest at Greenleaf Market.", "It was dearest at Corner Store 24."];
    assert receipt_summaries() == before;
}

test "a model failure during a chat is said as one" {
    kept_book();
    ASK = broken;
    try {
        answer("hello", []);
        assert False;
    } except ModelUnusable as e {
        assert str(e).startswith("no network: ");
    }
}
