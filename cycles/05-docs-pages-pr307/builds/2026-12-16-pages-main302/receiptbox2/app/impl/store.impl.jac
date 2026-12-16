impl key_of(name: str) -> str {
    return " ".join(name.lower().split());
}

impl money(cents: int) -> float {
    return round(cents / 100, 2);
}

impl all_shops -> list[Shop] {
    return sorted([root --> [?:Shop]], key=lambda (s: Shop) -> str { key_of(s.name) });
}

impl all_things -> list[Thing] {
    return sorted([root --> [?:Thing]], key=lambda (t: Thing) -> str { key_of(t.name) });
}

impl all_receipts -> list[Receipt] {
    found: list[Receipt] = [];
    for s in [root --> [?:Shop]] {
        found.extend([s ->:Issued:->]);
    }
    return sorted(found, key=lambda (r: Receipt) -> tuple[str, int] { (r.date, r.number) });
}

impl shop_of(r: Receipt) -> Shop {
    return [r <-:Issued:<-][0];
}

impl thing_of(l: Line) -> Thing {
    return [l ->:Of:->][0];
}

impl lines_of(r: Receipt) -> list[Line] {
    return [r ->:Holds:->];
}

impl receipts_with(t: Thing) -> list[Receipt] {
    found: list[Receipt] = [];
    for l in [t <-:Of:<-] {
        r = [l <-:Holds:<-][0];
        if r not in found {
            found.append(r);
        }
    }
    return found;
}

impl line_cents(l: Line) -> int {
    return round(l.quantity * l.cents);
}

impl receipt_cents(r: Receipt) -> int {
    return sum([line_cents(l) for l in lines_of(r)]);
}

impl find_shop(name: str) -> Shop | None {
    for s in [root --> [?:Shop]] {
        if key_of(s.name) == key_of(name) {
            return s;
        }
    }
    return None;
}

impl find_thing(name: str) -> Thing | None {
    for t in [root --> [?:Thing]] {
        if key_of(t.name) == key_of(name) {
            return t;
        }
    }
    return None;
}

impl find_receipt(number: int) -> Receipt | None {
    for r in all_receipts() {
        if r.number == number {
            return r;
        }
    }
    return None;
}

impl shop_named(name: str) -> Shop {
    found = find_shop(name);
    if found is not None {
        return found;
    }
    return root ++> Shop(name=" ".join(name.split()));
}

impl thing_named(name: str, category: str) -> Thing {
    found = find_thing(name);
    if found is not None {
        return found;
    }
    return root ++> Thing(name=" ".join(name.split()), category=category);
}

impl keep_receipt(
    shop: str, date: str, lines: list[tuple[str, float, int, str]], photo: str = "", number: int = 0
) -> Receipt {
    if number == 0 {
        number = next_number;
    }
    next_number = max(next_number, number + 1);
    r = shop_named(shop) +>:Issued:+> Receipt(number=number, date=date, photo=photo);
    for (name, quantity, cents, category) in lines {
        l = r +>:Holds:+> Line(quantity=quantity, cents=cents);
        l +>:Of:+> thing_named(name, category);
    }
    return r;
}

impl add_read(read: ReadReceipt, photo: str = "") -> Receipt {
    lines = [
        (l.thing, float(l.quantity), round(l.price * 100), l.category.name.lower())
        for l in read.lines
    ];
    return keep_receipt(read.shop, read.date, lines, photo);
}

impl delete_receipt(number: int) -> ReceiptRow {
    r = find_receipt(number);
    if r is None {
        raise NotFound(f"no receipt #{number}: `receiptbox receipts` lists them");
    }
    gone = receipt_row(r);
    shop = shop_of(r);
    things: list[Thing] = [];
    for l in lines_of(r) {
        t = thing_of(l);
        if t not in things {
            things.append(t);
        }
        del l;
    }
    del r;
    for t in things {
        if len([t <-:Of:<-]) == 0 {
            del t;
        }
    }
    if len([shop ->:Issued:->]) == 0 {
        del shop;
    }
    return gone;
}

impl clear_box {
    for s in [root --> [?:Shop]] {
        for r in [s ->:Issued:->] {
            for l in lines_of(r) {
                del l;
            }
            del r;
        }
        del s;
    }
    for t in [root --> [?:Thing]] {
        del t;
    }
    next_number = 1;
}

impl load_box(path: str) {
    clear_box();
    if not os.path.exists(path) {
        return;
    }
    try {
        with open(path, encoding="utf-8") as f {
            data: dict[str, any] = json.load(f);
        }
        for t in data["things"] {
            root ++> Thing(name=str(t["name"]), category=str(t["category"]));
        }
        for r in data["receipts"] {
            lines: list[tuple[str, float, int, str]] = [];
            for l in r["lines"] {
                lines.append((str(l["thing"]), float(l["quantity"]), int(l["cents"]), "other"));
            }
            keep_receipt(str(r["shop"]), str(r["date"]), lines, str(r["photo"]), int(r["number"]));
        }
        next_number = max(next_number, int(data["next"]));
    } except (ValueError, KeyError, TypeError) as e {
        raise BadBox(
            f"{path} is not a receipt box this program can read ({type(e).__name__}: {e})"
        );
    }
}

impl save_box(path: str) {
    things = [{"name": t.name, "category": t.category} for t in all_things()];
    receipts: list[dict[str, any]] = [];
    for r in sorted(all_receipts(), key=lambda (r: Receipt) -> int { r.number }) {
        receipts.append({
            "number": r.number,
            "date": r.date,
            "shop": shop_of(r).name,
            "photo": r.photo,
            "lines": [
                {"thing": thing_of(l).name, "quantity": l.quantity, "cents": l.cents}
                for l in lines_of(r)
            ],
        });
    }
    data = {"next": next_number, "things": things, "receipts": receipts};
    temp = path + ".new";
    with open(temp, "w", encoding="utf-8") as f {
        json.dump(data, f, indent=2);
        f.write("\n");
    }
    os.replace(temp, path);
}

impl shop_rows -> list[ShopRow] {
    rows: list[ShopRow] = [];
    for s in all_shops() {
        kept = [s ->:Issued:->];
        rows.append(
            ShopRow(
                name=s.name, receipts=len(kept), spent=money(sum([receipt_cents(r) for r in kept]))
            ),
        );
    }
    return rows;
}

impl receipt_row(r: Receipt) -> ReceiptRow {
    return ReceiptRow(
        number=r.number,
        date=r.date,
        shop=shop_of(r).name,
        lines=len(lines_of(r)),
        total=money(receipt_cents(r)),
    );
}

impl receipt_rows(month: str = "") -> list[ReceiptRow] {
    return [receipt_row(r) for r in all_receipts() if r.date.startswith(month)];
}

impl line_rows(number: int) -> list[LineRow] {
    r = find_receipt(number);
    if r is None {
        raise NotFound(f"no receipt #{number}");
    }
    rows: list[LineRow] = [];
    for l in lines_of(r) {
        t = thing_of(l);
        rows.append(
            LineRow(
                thing=t.name,
                category=t.category,
                quantity=l.quantity,
                price=money(l.cents),
                amount=money(line_cents(l)),
            ),
        );
    }
    return rows;
}

impl is_month(month: str) -> bool {
    return re.fullmatch(r"\d{4}-(0[1-9]|1[0-2])", month) is not None;
}

impl spending(month: str = "", split: str = "") -> Spending {
    if month != "" and not is_month(month) {
        raise ValueError(f"'{month}' is not a month: write it as YYYY-MM");
    }
    if split not in ["", "shop", "category"] {
        raise ValueError(f"'{split}' is no way to split spending: shop or category");
    }
    total = 0;
    groups: dict[str, int] = {};
    for r in all_receipts() {
        if not r.date.startswith(month) {
            continue;
        }
        for l in lines_of(r) {
            cents = line_cents(l);
            total += cents;
            if split == "shop" {
                name = shop_of(r).name;
                groups[name] = groups.get(name, 0) + cents;
            } elif split == "category" {
                name = thing_of(l).category;
                groups[name] = groups.get(name, 0) + cents;
            }
        }
    }
    rows = [SpentRow(name=k, spent=money(v)) for (k, v) in groups.items()];
    rows.sort(key=lambda (row: SpentRow) -> tuple[float, str] { (-row.spent, row.name) });
    return Spending(month=month, total=money(total), rows=rows);
}

impl prices_of(thing: str) -> ThingPrices {
    t = find_thing(thing);
    if t is None {
        raise NotFound(
            f"no thing named '{thing}' was bought: `receiptbox where` needs a name a receipt has"
        );
    }
    by_shop: dict[str, list[int]] = {};
    times: dict[str, int] = {};
    for l in [t <-:Of:<-] {
        r = [l <-:Holds:<-][0];
        name = shop_of(r).name;
        by_shop[name] = by_shop.get(name, []) + [l.cents];
    }
    for r in receipts_with(t) {
        name = shop_of(r).name;
        times[name] = times.get(name, 0) + 1;
    }
    rows = [
        PriceRow(shop=k, lowest=money(min(v)), highest=money(max(v)), times=times[k])
        for (k, v) in by_shop.items()
    ];
    rows.sort(key=lambda (row: PriceRow) -> tuple[float, str] { (row.lowest, row.shop) });
    return ThingPrices(thing=t.name, category=t.category, shops=rows);
}

impl thing_rows -> list[ThingRow] {
    return [
        ThingRow(name=t.name, category=t.category, times=len(receipts_with(t)))
        for t in all_things()
    ];
}

impl things_like(text: str) -> list[str] {
    return [t.name for t in all_things() if key_of(text) in key_of(t.name)];
}
