impl list_shops -> str {
    return shops_text();
}

impl list_receipts(month: str = "") -> str {
    return receipts_text(month);
}

impl show_receipt(receipt: int) -> str {
    return receipt_text(receipt);
}

impl spending(month: str = "", split: str = "") -> str {
    return spent_text(month, split);
}

impl where_bought(thing: str) -> str {
    return where_text(thing);
}

impl list_things(category: str = "") -> str {
    return things_text(category);
}

impl use_chatter(make: Callable[[list[Message]], dyn ByStreams] | None) {
    standin = make;
}

impl chatter(history: list[Message]) -> dyn ByStreams {
    if standin is not None {
        return standin(history);
    }
    return llm(tools=TOOLS, conversation=history);
}

impl say(question: str, history: list[Message]) -> str {
    written: list[str] = [];
    try {
        for event in answer(question, date.today().isoformat(), history) {
            if event.kind == ByEventKind.TEXT {
                written.append(event.text);
                print(event.text, end="", flush=True);
            }
        }
    } except ByError as e {
        print();
        raise ModelTrouble(explain(str(e)));
    } except CodecError {
        print();
        raise ModelTrouble(explain("the model's reply doesn't fit its result"));
    }
    print();
    return "".join(written);
}

impl chat -> int {
    print("Ask about your spending, such as: how much did I spend on drinks in May?");
    print("An empty line, `quit` or Ctrl-D ends the chat.");
    history: list[Message] = [];
    forever {
        try {
            question = input("> ").strip();
        } except EOFError {
            print();
            break;
        } except KeyboardInterrupt {
            print();
            break;
        }
        if question == "" or question.lower() in ["quit", "exit", "bye"] {
            break;
        }
        try {
            say(question, history);
        } except KeyboardInterrupt {
            print();
            continue;
        }
    }
    return 0;
}
