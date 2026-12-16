import io;
import os;
import sys;
import tempfile;
import from stdjac { By, ByCall, ByError, ByEvent, ByEventKind, ByStreams, ByTool, Message }

glob PNG: bytes = b"\x89PNG\r\n\x1a\n",
     JPEG: bytes = b"\xff\xd8\xff\xe0";

def kept_data -> str {
    path = os.path.join(tempfile.mkdtemp(), "receiptbox.db");
    book = Book(path=path);
    book.add(
        NewReceipt(
            shop="Corner Store 24",
            date="2026-05-11",
            lines=[
                NewLine(thing="Milk 1L", quantity=1.0, price=1.45, category=Category.FOOD),
                NewLine(thing="Cola 2L", quantity=2.0, price=1.89, category=Category.DRINK),
            ],
        ),
    );
    book.close();
    return path;
}

test "the plain commands work on what is kept" {
    data = kept_data();
    assert run(["shops"], data) == 0;
    assert run(["receipts"], data) == 0;
    assert run(["receipts", "--month", "2026-05"], data) == 0;
    assert run(["show", "1"], data) == 0;
    assert run(["spent"], data) == 0;
    assert run(["spent", "--month", "2026-05", "--by", "category"], data) == 0;
    assert run(["spent", "--by", "shop"], data) == 0;
    assert run(["where", "cola"], data) == 0;
}

test "what is kept stays kept between runs" {
    data = kept_data();
    assert run(["delete", "1"], data) == 0;
    book = Book(path=data);
    assert book.receipts() == [] and book.shops() == [] and book.things() == [];
    book.close();
}

test "a wrong name is status 1" {
    data = kept_data();
    assert run(["show", "9"], data) == 1;
    assert run(["delete", "9"], data) == 1;
    assert run(["where", "caviar"], data) == 1;
    book = Book(path=data);
    assert len(book.receipts()) == 1;
    book.close();
}

test "a wrong command line is status 2" {
    data = kept_data();
    assert run([], data) == 2;
    assert run(["frobnicate"], data) == 2;
    assert run(["spent", "--month", "May"], data) == 2;
    assert run(["spent", "--month", "2026-13"], data) == 2;
    assert run(["spent", "--by", "colour"], data) == 2;
    assert run(["delete", "one"], data) == 2;
    assert run(["delete"], data) == 2;
    assert run(["config", "colour", "red"], data) == 2;
}

test "help is status 0" {
    assert run(["--help"], kept_data()) == 0;
    assert run(["spent", "--help"], kept_data()) == 0;
}

test "settings are kept" {
    data = kept_data();
    assert run(["config", "model", "gpt-4.1-mini"], data) == 0;
    book = Book(path=data);
    assert book.setting("model") == "gpt-4.1-mini";
    book.close();
    assert run(["config", "model", "--unset"], data) == 0;
    book = Book(path=data);
    assert book.setting("model") == "";
    book.close();
}

obj FixedReader(By) {
    has replies: list[dict[str, any]] = [],
        failure: str = "",
        seen: list[str] = [];

    def invoke(call: ByCall) -> any {
        self.seen.append(call.name);
        if self.failure != "" {
            raise ByError(self.failure);
        }
        return call.decode(self.replies[(len(self.seen) - 1) % len(self.replies)]);
    }
}

obj FixedChat(ByStreams) {
    has tools: list[ByTool],
        conversation: list[Message],
        failure: str = "",
        heard: list[str] = [];

    def stream(call: ByCall) -> Iterator[ByEvent] {
        if self.failure != "" {
            raise ByError(self.failure);
        }
        self.heard.append(f"{call.args['message']} after {len(self.conversation)}");
        for t in self.tools {
            if t.name == "where_bought" {
                value: any = t.call({"thing": "milk"}).value;
                yield ByEvent(kind=ByEventKind.TEXT, text="Milk is cheapest at ");
                yield ByEvent(kind=ByEventKind.TEXT, text=value[0]["places"][0]["shop"] + ".");
            }
        }
        self.conversation.append(Message(role="user", parts=[]));
        self.conversation.append(Message(role="assistant", parts=[]));
        yield ByEvent(kind=ByEventKind.DONE, text="");
    }
}

def reply(shop: str, date: str, price: float) -> dict[str, any] {
    return {
        "seen": "A printed shop receipt.",
        "is_receipt": True,
        "shop": shop,
        "date": date,
        "lines": [
            {"thing": "Milk 1L", "quantity": 1, "price": price, "category": "FOOD"},
            {"thing": "Cola 2L", "quantity": 2, "price": 1.89, "category": "DRINK"},
        ],
    };
}

def photo(name: str, head: bytes) -> str {
    path = os.path.join(tempfile.mkdtemp(), name);
    with open(path, "wb") as f {
        f.write(head + os.urandom(64));
    }
    return path;
}

def with_key -> dict[str, str] {
    kept: dict[str, str] = {};
    for name in ["OPENAI_API_KEY", "JAC_LLM_KEY", "JAC_LLM_ADDRESS"] {
        if name in os.environ {
            kept[name] = os.environ[name];
            del os.environ[name];
        }
    }
    os.environ["OPENAI_API_KEY"] = "sk-test";
    return kept;
}

def put_back(kept: dict[str, str]) {
    for name in ["OPENAI_API_KEY", "JAC_LLM_KEY", "JAC_LLM_ADDRESS"] {
        if name in os.environ {
            del os.environ[name];
        }
    }
    for (name, value) in kept.items() {
        os.environ[name] = value;
    }
    read_with(None);
    chat_with(None);
}

def printed(argv: list[str], data: str, typed: str = "") -> tuple[int, str] {
    out = io.StringIO();
    (old_out, old_in) = (sys.stdout, sys.stdin);
    sys.stdout = out;
    sys.stdin = io.StringIO(typed);
    try {
        status = run(argv, data);
    } finally {
        (sys.stdout, sys.stdin) = (old_out, old_in);
    }
    return (status, out.getvalue());
}

test "add reads each photo with the model and keeps it" {
    kept = with_key();
    reader = FixedReader(
        replies=[
            reply("Greenleaf Market", "2026-05-03", 1.19),
            reply("Corner Store 24", "2026-05-11", 1.45),
        ],
    );
    read_with(reader);
    try {
        data = os.path.join(tempfile.mkdtemp(), "receiptbox.db");
        (status, out) = printed(["add", photo("a.png", PNG), photo("b.jpg", JPEG)], data);
        assert status == 0 and len(reader.seen) == 2;
        assert "receipt 1, Greenleaf Market, 2026-05-03, 2 lines, 4.97" in out;
        assert "Cola 2L (drink): 2 x 1.89" in out;
        book = Book(path=data);
        assert [s.shop for s in book.shops()] == ["Corner Store 24", "Greenleaf Market"];
        assert [p.lowest for p in book.where("milk")[0].places] == [1.19, 1.45];
        book.close();
    } finally {
        put_back(kept);
    }
}

test "a photo kept before, or the same receipt again, is not kept twice" {
    kept = with_key();
    reader = FixedReader(replies=[reply("Greenleaf Market", "2026-05-03", 1.19)]);
    read_with(reader);
    try {
        data = os.path.join(tempfile.mkdtemp(), "receiptbox.db");
        first = photo("a.png", PNG);
        assert run(["add", first], data) == 0;
        (status, out) = printed(["add", first, photo("a-again.jpg", JPEG)], data);
        assert status == 0
            and "kept already, as receipt 1" in out
            and "the same receipt as receipt 1" in out;
        assert len(reader.seen) == 2;
        book = Book(path=data);
        assert len(book.receipts()) == 1;
        book.close();
    } finally {
        put_back(kept);
    }
}

test "a wrong photo is refused before anything is sent to the model" {
    kept = with_key();
    reader = FixedReader(replies=[reply("Greenleaf Market", "2026-05-03", 1.19)]);
    read_with(reader);
    try {
        data = os.path.join(tempfile.mkdtemp(), "receiptbox.db");
        assert run(["add", photo("a.png", PNG), photo("notes.txt", b"milk 1.19")], data) == 1;
        assert run(["add", photo("big.png", PNG + bytes(2 * 1024 * 1024))], data) == 1;
        assert run(["add", "/no/such/photo.png"], data) == 1;
        assert reader.seen == [];
        book = Book(path=data);
        assert book.receipts() == [];
        book.close();
    } finally {
        put_back(kept);
    }
}

test "a model that cannot be used is status 3" {
    kept = with_key();
    try {
        data = os.path.join(tempfile.mkdtemp(), "receiptbox.db");
        del os.environ["OPENAI_API_KEY"];
        reader = FixedReader(replies=[reply("Greenleaf Market", "2026-05-03", 1.19)]);
        read_with(reader);
        assert run(["add", photo("a.png", PNG)], data) == 3;
        assert run(["ask", "hello"], data) == 3;
        assert reader.seen == [];
        os.environ["OPENAI_API_KEY"] = "sk-wrong";
        for failure in [
            "the model's API answered 401: {\"error\": {\"message\": \"Incorrect API key\"}}",
            "the model's API can't be reached: Connection refused",
            "read_receipt: the model's reply doesn't fit its result (.lines): []",
        ] {
            read_with(FixedReader(failure=failure));
            assert run(["add", photo("a.png", PNG)], data) == 3;
            chat_with(
                lambda (tools: list[ByTool], conversation: list[Message]) -> FixedChat {
                    FixedChat(tools=tools, conversation=conversation, failure=failure)
                },
            );
            assert run(["ask", "hello"], data) == 3;
        }
        book = Book(path=data);
        assert book.receipts() == [];
        book.close();
    } finally {
        put_back(kept);
    }
}

test "ask answers one question, or chats until the chat ends, and changes nothing" {
    kept = with_key();
    heard: list[str] = [];
    chat_with(
        lambda (tools: list[ByTool], conversation: list[Message]) -> FixedChat {
            FixedChat(tools=tools, conversation=conversation, heard=heard)
        },
    );
    try {
        data = kept_data();
        (status, out) = printed(["ask", "where", "is", "milk", "cheapest?"], data);
        assert status == 0 and out == "Milk is cheapest at Corner Store 24.\n";
        (status, out) = printed(
            ["ask"], data, "where is milk cheapest?\n\nand cola?\nexit\nnot asked\n"
        );
        assert status == 0 and out.count("Milk is cheapest at Corner Store 24.") == 2;
        assert heard == [
            "where is milk cheapest? after 0",
            "where is milk cheapest? after 0",
            "and cola? after 2",
        ];
        (status, out) = printed(["ask"], data, "one more\n");
        assert status == 0 and heard[-1] == "one more after 0";
        book = Book(path=data);
        assert len(book.receipts()) == 1 and len(book.things()) == 2;
        book.close();
    } finally {
        put_back(kept);
    }
}
