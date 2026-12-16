impl today -> str {
    return date.today().isoformat();
}

impl list_shops -> str {
    rows = shops();
    if not rows {
        return "No receipts are kept yet.";
    }
    return "\n".join([f"{s.name}: {s.receipts} receipts, {money(s.cents)} spent" for s in rows]);
}

impl list_receipts(month: str = "") -> str {
    rows = receipts(month);
    if not rows {
        return "No receipts" + (f" in {month}." if month else " are kept yet.");
    }
    out: list[str] = [];
    for r in rows {
        out.append(f"Receipt #{r.number}, {r.date}, {r.shop}, total {money(r.cents)}:");
        for l in r.lines {
            out.append(
                f"  {l.thing} ({l.category}): {l.qty:g} x {money(l.unit)} = {money(l.amount)}"
            );
        }
    }
    return "\n".join(out);
}

impl spending(month: str = "", group: str = "") -> str {
    if group not in ["", "shop", "category"] {
        return "group is '', 'shop' or 'category'.";
    }
    rows = spent(month, group);
    whole = sum([t.cents for t in rows]);
    span = f" in {month}" if month else " over all receipts";
    if group == "" {
        return f"Spent{span}: {money(whole)}";
    }
    lines = [f"{t.key}: {money(t.cents)}" for t in rows];
    return "\n".join([f"Spent{span}, by {group}:"] + lines + [f"total: {money(whole)}"]);
}

impl where_bought(thing: str) -> str {
    try {
        rows = where(thing);
    } except NotFound as e {
        return str(e);
    }
    return "\n".join([
        f"{p.thing} at {p.shop}: lowest {money(p.lowest)}, highest {money(p.highest)} for one, "
        f"bought {p.times} times"
        for p in rows
    ]);
}

impl chat_model(tools: list[ByTool], conversation: list[Message]) -> dyn ByStreams {
    if STANDIN is not None {
        return STANDIN(tools, conversation);
    }
    return llm(tools=tools, conversation=conversation, system_prompt=GUIDE);
}

impl say(message: str, history: list[Message], live: bool) -> str {
    said = "";
    try {
        for event in answer(message, history) {
            if event.kind == ByEventKind.TEXT {
                print(event.text, end="", flush=True);
                said += event.text;
            } elif event.kind == ByEventKind.TOOL_CALL and live {
                print(f"\033[2m[{event.tool}]\033[0m ", end="", flush=True);
            }
        }
    } except (ByError, CodecError) as e {
        if said or live {
            print();
        }
        raise ModelProblem(why(str(e), isinstance(e, CodecError)));
    }
    print();
    return said;
}

impl chat -> int {
    live = sys.stdin.isatty();
    history: list[Message] = [];
    if live {
        print("Ask about your spending. `quit` or Ctrl-D ends the chat.");
    }
    while True {
        try {
            line = input("you> " if live else "");
        } except (EOFError, KeyboardInterrupt) {
            if live {
                print();
            }
            return 0;
        }
        message = line.strip();
        if message == "" {
            continue;
        }
        if message.lower() in ["quit", "exit", "bye"] {
            return 0;
        }
        try {
            say(message, history, live);
        } except KeyboardInterrupt {
            print();
            return 0;
        }
    }
    return 0;
}
