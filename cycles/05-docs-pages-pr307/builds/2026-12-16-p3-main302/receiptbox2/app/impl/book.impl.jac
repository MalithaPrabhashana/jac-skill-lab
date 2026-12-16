impl same_name(a: str, b: str) -> bool {
    return " ".join(a.lower().split()) == " ".join(b.lower().split());
}

impl cents_of(amount: float) -> int {
    return int(round(amount * 100.0));
}

impl checked_date(text: str) -> str {
    t = text.strip();
    if re.fullmatch(r"\d{4}-\d{2}-\d{2}", t) is None {
        return "";
    }
    (y, m, d) = (int(t[0:4]), int(t[5:7]), int(t[8:10]));
    if m < 1 or m > 12 or d < 1 or d > 31 or y < 1900 {
        return "";
    }
    return t;
}

impl find_shop(name: str) -> Shop | None {
    for s in [root --> [?:Shop]] {
        if same_name(s.name, name) {
            return s;
        }
    }
    return None;
}

impl find_thing(name: str) -> Thing | None {
    for t in [root --> [?:Thing]] {
        if same_name(t.name, name) {
            return t;
        }
    }
    return None;
}

impl find_receipt(wanted: int) -> Receipt | None {
    found = [root --> [?:Receipt, number == wanted]];
    return found[0] if found else None;
}

impl shop_of(r: Receipt) -> Shop {
    return [r ->:At:->][0];
}

impl receipt_total(r: Receipt) -> int {
    return sum([ln.cents for ln in [r ->:Holds:->]]);
}

impl receipts_in(month: str) -> list[Receipt] {
    kept = [r for r in [root --> [?:Receipt]] if month == "" or r.date.startswith(month + "-")];
    return sorted(kept, key=lambda (r: Receipt) -> tuple[str, int] { (r.date, r.number) });
}

impl add_receipt(
    shop: str, date: str, lines: list[LineRow], photo: str = "", digest: str = ""
) -> Receipt {
    at = find_shop(shop);
    if at is None {
        at = root ++> Shop(name=" ".join(shop.split()));
    }
    r = root ++> Receipt(number=next_number, date=checked_date(date), photo=photo, digest=digest);
    next_number += 1;
    r +>:At:+> at;
    for ln in lines {
        thing = find_thing(ln.thing);
        if thing is None {
            thing = root ++> Thing(
                name=" ".join(ln.thing.split()),
                category=category_named(ln.category) or Category.OTHER,
            );
        }
        line = r +>:Holds:+> Line(
            quantity=ln.quantity, unit_cents=cents_of(ln.unit_price), cents=cents_of(ln.amount)
        );
        line +>:Of:+> thing;
    }
    return r;
}

impl keep_draft(draft: Draft, photo: str = "", digest: str = "") -> Receipt {
    lines = [
        LineRow(
            thing=d.thing,
            category=d.category.name.lower(),
            quantity=d.quantity,
            unit_price=d.unit_price,
            amount=d.amount,
        )
        for d in draft.lines
        if d.thing.strip() != ""
    ];
    return add_receipt(draft.shop, draft.date, lines, photo, digest);
}

impl receipt_with_digest(photo_digest: str) -> int {
    found = [root --> [?:Receipt, digest == photo_digest]];
    return found[0].number if found and photo_digest != "" else 0;
}

impl drop_receipt(number: int) -> bool {
    r = find_receipt(number);
    if r is None {
        return False;
    }
    at = shop_of(r);
    things: list[Thing] = [];
    for ln in [r ->:Holds:->] {
        for t in [ln ->:Of:->] {
            if t not in things {
                things.append(t);
            }
        }
        del ln;
    }
    del r;
    if not [at <-:At:<-] {
        del at;
    }
    for t in things {
        if not [t <-:Of:<-] {
            del t;
        }
    }
    return True;
}

impl row_of(r: Receipt) -> ReceiptRow {
    return ReceiptRow(
        number=r.number,
        date=r.date,
        shop=shop_of(r).name,
        lines=len([r ->:Holds:->]),
        total=receipt_total(r) / 100.0,
    );
}

impl receipt_rows(month: str = "") -> list[ReceiptRow] {
    return [row_of(r) for r in receipts_in(month)];
}

impl receipt_lines(number: int) -> list[LineRow] {
    r = find_receipt(number);
    if r is None {
        return [];
    }
    rows: list[LineRow] = [];
    for ln in [r ->:Holds:->] {
        t = [ln ->:Of:->][0];
        rows.append(
            LineRow(
                thing=t.name,
                category=t.category.name.lower(),
                quantity=ln.quantity,
                unit_price=ln.unit_cents / 100.0,
                amount=ln.cents / 100.0,
            ),
        );
    }
    return rows;
}

impl shop_rows -> list[ShopRow] {
    rows: list[ShopRow] = [];
    for s in [root --> [?:Shop]] {
        bought = [r for r in [s <-:At:<-]];
        rows.append(
            ShopRow(
                name=s.name,
                receipts=len(bought),
                spent=sum([receipt_total(r) for r in bought]) / 100.0,
            ),
        );
    }
    return sorted(rows, key=lambda (row: ShopRow) -> str { row.name.lower() });
}

impl spending(month: str = "", grouping: str = "") -> Spent {
    kept = receipts_in(month);
    sums: dict[str, int] = {};
    total = 0;
    for r in kept {
        for ln in [r ->:Holds:->] {
            total += ln.cents;
            label = "";
            if grouping == "shop" {
                label = shop_of(r).name;
            } elif grouping == "category" {
                label = [ln ->:Of:->][0].category.name.lower();
            }
            if label != "" {
                sums[label] = sums.get(label, 0) + ln.cents;
            }
        }
    }
    groups = [Group(label=k, spent=v / 100.0) for (k, v) in sums.items()];
    groups = sorted(groups, key=lambda (g: Group) -> tuple[float, str] { (-g.spent, g.label) });
    return Spent(total=total / 100.0, receipts=len(kept), groups=groups);
}

impl matching_things(name: str) -> list[Thing] {
    every = [root --> [?:Thing]];
    exact = [t for t in every if same_name(t.name, name)];
    if exact {
        return exact;
    }
    words = name.lower().split();
    if not words {
        return [];
    }
    return [t for t in every if all([w in t.name.lower() for w in words])];
}

impl prices_of(name: str) -> list[ThingPrices] {
    found: list[ThingPrices] = [];
    for t in matching_things(name) {
        by_shop: dict[str, PricePaid] = {};
        for ln in [t <-:Of:<-] {
            r = [ln <-:Holds:<-][0];
            s = shop_of(r).name;
            p = ln.unit_cents / 100.0;
            if s in by_shop {
                seen = by_shop[s];
                by_shop[s] = PricePaid(
                    shop=s,
                    lowest=min(seen.lowest, p),
                    highest=max(seen.highest, p),
                    times=seen.times + 1,
                );
            } else {
                by_shop[s] = PricePaid(shop=s, lowest=p, highest=p, times=1);
            }
        }
        shops = sorted(
            list(by_shop.values()),
            key=lambda (p: PricePaid) -> tuple[float, str] { (p.lowest, p.shop) },
        );
        found.append(ThingPrices(thing=t.name, category=t.category.name.lower(), shops=shops));
    }
    return sorted(found, key=lambda (tp: ThingPrices) -> str { tp.thing.lower() });
}

impl thing_rows(category: str = "") -> list[ThingRow] {
    rows: list[ThingRow] = [];
    for t in [root --> [?:Thing]] {
        if category != "" and t.category.name.lower() != category.strip().lower() {
            continue;
        }
        lines = [t <-:Of:<-];
        rows.append(
            ThingRow(
                name=t.name,
                category=t.category.name.lower(),
                bought=len(lines),
                spent=sum([ln.cents for ln in lines]) / 100.0,
            ),
        );
    }
    return sorted(rows, key=lambda (row: ThingRow) -> str { row.name.lower() });
}

impl book_data -> dict[str, any] {
    receipts: list[any] = [];
    for r in sorted([root --> [?:Receipt]], key=lambda (r: Receipt) -> int { r.number }) {
        lines: list[any] = [];
        for ln in [r ->:Holds:->] {
            t = [ln ->:Of:->][0];
            lines.append({
                "thing": t.name,
                "category": t.category.name.lower(),
                "quantity": ln.quantity,
                "unit_cents": ln.unit_cents,
                "cents": ln.cents,
            });
        }
        receipts.append({
            "number": r.number,
            "shop": shop_of(r).name,
            "date": r.date,
            "photo": r.photo,
            "digest": r.digest,
            "lines": lines,
        });
    }
    return {"receiptbox": 1, "next_number": next_number, "receipts": receipts};
}

impl save_book(path: str = BOOK_FILE) {
    passing = path + ".tmp";
    with open(passing, "w") as f {
        f.write(json.dumps(book_data(), indent=2) + "\n");
    }
    os.replace(passing, path);
}

impl open_book(path: str = BOOK_FILE) {
    for n in [root -->] {
        del n;
    }
    next_number = 1;
    if not os.path.exists(path) {
        return;
    }
    try {
        with open(path) as f {
            data: any = json.loads(f.read());
        }
        for rec in data["receipts"] {
            lines = [
                LineRow(
                    thing=str(ln["thing"]),
                    category=str(ln["category"]),
                    quantity=float(ln["quantity"]),
                    unit_price=int(ln["unit_cents"]) / 100.0,
                    amount=int(ln["cents"]) / 100.0,
                )
                for ln in rec["lines"]
            ];
            next_number = int(rec["number"]);
            add_receipt(
                str(rec["shop"]), str(rec["date"]), lines, str(rec["photo"]), str(rec["digest"])
            );
        }
        next_number = int(data["next_number"]);
    } except (ValueError, KeyError, TypeError) as e {
        raise BookError(f"{path} can't be read: {e}");
    }
}
