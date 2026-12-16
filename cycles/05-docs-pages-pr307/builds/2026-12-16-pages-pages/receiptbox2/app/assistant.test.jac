import os;
import sqlite3;
import tempfile;
import from stdjac { ByCall, ByEvent, ByEventKind, ByStreams, ByTool, Message }

obj ScriptedChat(ByStreams) {
    has tools: list[ByTool],
        conversation: list[Message],
        tool: str,
        args: dict[str, any],
        log: list[str];

    def stream(call: ByCall) -> Iterator[ByEvent] {
        self.log.append(f"{call.args['message']} after {len(self.conversation)} messages");
        for t in self.tools {
            if t.name == self.tool {
                yield ByEvent(kind=ByEventKind.TOOL_CALL, tool=t.name, args=self.args);
                value: any = t.call(self.args).value;
                yield ByEvent(kind=ByEventKind.TEXT, text="You spent ");
                yield ByEvent(kind=ByEventKind.TEXT, text=f"{value['total']:.2f}.");
            }
        }
        self.conversation.append(Message(role="user", parts=[]));
        self.conversation.append(Message(role="assistant", parts=[]));
        yield ByEvent(kind=ByEventKind.DONE, text="");
    }
}

def kept_book -> str {
    path = os.path.join(tempfile.mkdtemp(), "receiptbox.db");
    book = Book(path=path);
    book.add(
        NewReceipt(
            shop="Greenleaf Market",
            date="2026-05-03",
            lines=[
                NewLine(thing="Milk 1L", quantity=2.0, price=1.19, category=Category.FOOD),
                NewLine(thing="Orange juice", quantity=1.0, price=2.99, category=Category.DRINK),
            ],
        ),
    );
    book.add(
        NewReceipt(
            shop="Corner Store 24",
            date="2026-05-11",
            lines=[NewLine(thing="Cola 2L", quantity=2.0, price=1.89, category=Category.DRINK)],
        ),
    );
    book.close();
    return path;
}

test "the assistant's actions only read" {
    desk = Desk(book=Book(path=kept_book(), readonly=True));
    tools = desk_tools(desk);
    assert sorted([t.name for t in tools]) == [
        "purchases",
        "receipt_lines",
        "receipts",
        "shops",
        "spending",
        "where_bought",
    ];
    calls: list[dict[str, any]] = [
        {},
        {"month": ""},
        {"receipt": 1},
        {"month": "2026-05", "per": "category"},
        {"thing": "milk"},
        {"thing": "", "category": "drink", "shop": "", "month": "2026-05"},
    ];
    for (t, args) in zip(tools, calls) {
        t.call(args);
    }
    assert len(desk.purchases("", "drink", "", "2026-05")) == 2;
    assert desk.spending("2026-05", "category").parts[0].name == "drink";
    try {
        desk.book.add(
            NewReceipt(
                shop="X", date="2026-05-01", lines=[NewLine(thing="Tea", quantity=1.0, price=1.0)]
            ),
        );
        assert False;
    } except sqlite3.OperationalError {}
    try {
        desk.book.delete(1);
        assert False;
    } except sqlite3.OperationalError {}
    assert len(desk.receipts("")) == 2 and len(desk.shops()) == 2;
    desk.book.close();
}

test "a chat answers through the tools, as it is written, and remembers" {
    log: list[str] = [];
    chat_with(
        lambda (tools: list[ByTool], conversation: list[Message]) -> ScriptedChat {
            ScriptedChat(
                tools=tools,
                conversation=conversation,
                tool="spending",
                args={"month": "2026-05", "per": "category"},
                log=log,
            )
        },
    );
    desk = Desk(book=Book(path=kept_book(), readonly=True));
    history: list[Message] = [];
    try {
        pieces: list[str] = [];
        called: list[str] = [];
        for event in chat("how much did I spend on drinks in May?", desk, history) {
            if event.kind == ByEventKind.TEXT {
                pieces.append(event.text);
            } elif event.kind == ByEventKind.TOOL_CALL {
                called.append(event.tool);
            }
        }
        assert pieces == ["You spent ", "9.15."];
        assert called == ["spending"];
        for event in chat("and in June?", desk, history) {}
        assert log == [
            "how much did I spend on drinks in May? after 0 messages",
            "and in June? after 2 messages",
        ];
        assert len(history) == 4;
    } finally {
        chat_with(None);
        desk.book.close();
    }
}

test "the assistant is told today's date and that it cannot change anything" {
    text = instructions();
    assert datetime.date.today().isoformat() in text;
    assert "cannot add, change or delete" in text;
}
