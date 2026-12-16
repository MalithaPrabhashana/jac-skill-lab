impl list_shops -> str {
    rows = shop_rows();
    if not rows {
        return "No receipts are kept yet.";
    }
    return "\n".join([f"{r.name}: {r.receipts} receipts, {money(r.spent)} spent" for r in rows]);
}

impl list_receipts -> str {
    rows = receipt_rows();
    if not rows {
        return "No receipts are kept yet.";
    }
    return "\n".join([
        f"receipt {r.number}: {r.date or 'no date'}, {r.shop}, {r.items} items, total "
        f"{money(r.total)}"
        for r in rows
    ]);
}

impl list_things -> str {
    rows = thing_rows();
    if not rows {
        return "Nothing has been bought yet.";
    }
    return "\n".join([f"{r.name} ({r.category}): on {r.times} lines" for r in rows]);
}

impl spending(month: str = "", group: str = "") -> str {
    span = month.strip();
    if span and not month_ok(span) {
        return f"'{month}' is no month: write it YYYY-MM.";
    }
    split = group.strip().lower();
    if split not in ["", "shop", "category"] {
        return "group is 'shop', 'category' or empty.";
    }
    rows = spent_rows(month=span, group=split);
    where_ = f" in {span}" if span else "";
    total = sum([r.amount for r in rows]);
    if not split {
        return f"Spent{where_}: {money(total)}";
    }
    lines = [f"{r.label}: {money(r.amount)}" for r in rows];
    lines.append(f"total{where_}: {money(total)}");
    return "\n".join(lines);
}

impl prices(thing: str) -> str {
    try {
        rows = price_rows(thing);
    } except NotFound as e {
        return str(e);
    }
    return "\n".join([
        f"{r.thing} at {r.shop}: lowest {money(r.lowest)}, highest {money(r.highest)}, bought "
        f"{r.times} times"
        for r in rows
    ]);
}

impl find_lines(month: str = "", shop: str = "", category: str = "", thing: str = "") -> str {
    rows = line_rows(month=month.strip(), shop=shop, category=category, thing=thing);
    if not rows {
        return "No lines match.";
    }
    return "\n".join([
        f"receipt {r.receipt}, {r.date or 'no date'}, {r.shop}: {r.thing} ({r.category}), "
        f"{r.qty:g} x {money(r.price)} = {money(r.amount)}"
        for r in rows
    ]);
}

impl use_talker(answerer: dyn ByStreams) {
    TALKER = answerer;
}

impl tool_note(event: ByEvent) -> str {
    given = [f"{k}={v}" for (k, v) in event.args.items() if v not in ["", None]];
    return f"  (looking at {event.tool}" + (" " + ", ".join(given) if given else "") + ")";
}

impl chat(lines: Iterator[str], interactive: bool = False) -> int {
    today = date.today().isoformat();
    for line in lines {
        question = line.strip();
        if not question {
            if interactive {
                break;
            }
            continue;
        }
        if question.lower() in ["quit", "exit", "bye"] {
            break;
        }
        if not interactive {
            print(f"you> {question}");
        }
        try {
            fresh = True;
            for event in answer(question, today) {
                if event.kind == ByEventKind.TEXT {
                    print(event.text, end="", flush=True);
                    fresh = event.text.endswith("\n");
                } elif event.kind == ByEventKind.TOOL_CALL {
                    if not fresh {
                        print();
                    }
                    print(tool_note(event), flush=True);
                    fresh = True;
                }
            }
            if not fresh {
                print();
            }
            print(flush=True);
        } except ByError as e {
            print();
            print(f"receiptbox: {why(e)}", file=sys.stderr);
            return 3;
        } except CodecError as e {
            print();
            print(f"receiptbox: {why(e)}", file=sys.stderr);
            return 3;
        }
    }
    return 0;
}
