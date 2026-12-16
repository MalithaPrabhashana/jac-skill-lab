impl key_of(name: str) -> str {
    return " ".join(name.lower().split());
}

impl cents(x: float) -> float {
    return round(x + 0.0, 2);
}

impl valid_month(month: str) -> bool {
    if len(month) != 7 or month[4] != "-" {
        return False;
    }
    if not (month[:4].isdigit() and month[5:].isdigit()) {
        return False;
    }
    m = int(month[5:]);
    return m >= 1 and m <= 12;
}

impl valid_date(date: str) -> bool {
    if len(date) != 10 or date[7] != "-" or not valid_month(date[:7]) {
        return False;
    }
    if not date[8:].isdigit() {
        return False;
    }
    d = int(date[8:]);
    return d >= 1 and d <= 31;
}

impl shop_named(name: str) -> Shop {
    wanted = key_of(name);
    for s in [root --> [?:Shop]] {
        if key_of(s.name) == wanted {
            return s;
        }
    }
    return root ++> Shop(name=" ".join(name.split()));
}

impl thing_named(name: str, category: str) -> Thing {
    wanted = key_of(name);
    for t in [root --> [?:Thing]] {
        if key_of(t.name) == wanted {
            return t;
        }
    }
    kind = category if category in CATEGORIES else "other";
    return root ++> Thing(name=" ".join(name.split()), category=kind);
}

impl shop_of(r: Receipt) -> str {
    found = [r ->:At:->];
    return found[0].name if found else "";
}

impl row_of(r: Receipt) -> ReceiptRow {
    lines: list[Line] = [];
    for t in [r ->:Bought:->] {
        for e in [edge r ->:Bought:-> t] {
            lines.append(
                Line(thing=t.name, qty=e.qty, each=e.each, total=e.total, category=t.category)
            );
        }
    }
    total = cents(sum([l.total for l in lines]));
    return ReceiptRow(
        number=r.number, shop=shop_of(r), date=r.date, photo=r.photo, lines=lines, total=total
    );
}

impl Book.load {
    for old in [root --> [?:Receipt]] {
        self.delete(old.number);
    }
    self.next = 1;
    if not os.path.exists(self.path) {
        return;
    }
    with open(self.path) as f {
        data: dict[str, any] = json.load(f);
    }
    for r in data.get("receipts", []) {
        lines: list[Line] = [];
        for l in r.get("lines", []) {
            lines.append(
                Line(
                    thing=str(l["thing"]),
                    qty=float(l.get("qty", 1.0)),
                    each=float(l.get("each", 0.0)),
                    total=float(l.get("total", 0.0)),
                    category=str(l.get("category", "other")),
                ),
            );
        }
        self.next = int(r["number"]);
        self.add(
            str(r["shop"]), str(r["date"]), lines, str(r.get("photo", "")), str(r.get("digest", ""))
        );
    }
    self.next = max(self.next, int(data.get("next", 1)));
}

impl Book.save {
    kept: list[dict[str, any]] = [];
    for row in self.receipts() {
        r = self.find(row.number);
        kept.append({
            "number": row.number,
            "shop": row.shop,
            "date": row.date,
            "photo": row.photo,
            "digest": r.digest if r is not None else "",
            "lines": [
                {
                    "thing": l.thing,
                    "category": l.category,
                    "qty": l.qty,
                    "each": l.each,
                    "total": l.total,
                }
                for l in row.lines
            ],
        });
    }
    data: dict[str, any] = {"version": 1, "next": self.next, "receipts": kept};
    part = self.path + ".part";
    with open(part, "w") as f {
        json.dump(data, f, indent=1);
        f.write("\n");
    }
    os.replace(part, self.path);
}

impl Book.add(shop: str, date: str, lines: list[Line], photo: str = "", digest: str = "") -> int {
    number = self.next;
    self.next += 1;
    r = root ++> Receipt(number=number, date=date, photo=photo, digest=digest);
    r +>:At:+> shop_named(shop);
    for l in lines {
        t = thing_named(l.thing, l.category);
        r +>:Bought(qty=l.qty, each=cents(l.each), total=cents(l.total)):+> t;
    }
    return number;
}

impl Book.find(number: int) -> Receipt | None {
    wanted = number;
    found = [root --> [?:Receipt, number == wanted]];
    return found[0] if found else None;
}

impl Book.with_digest(digest: str) -> Receipt | None {
    wanted = digest;
    if not wanted {
        return None;
    }
    found = [root --> [?:Receipt, digest == wanted]];
    return found[0] if found else None;
}

impl Book.receipt(number: int) -> ReceiptRow | None {
    r = self.find(number);
    return row_of(r) if r is not None else None;
}

impl Book.receipts(month: str = "", shop: str = "") -> list[ReceiptRow] {
    rows: list[ReceiptRow] = [];
    for r in [root --> [?:Receipt]] {
        if month and not r.date.startswith(month) {
            continue;
        }
        row = row_of(r);
        if shop and key_of(shop) not in key_of(row.shop) {
            continue;
        }
        rows.append(row);
    }
    return sorted(rows, key=lambda (x: ReceiptRow) -> tuple[str, int] { (x.date, x.number) });
}

impl Book.shops -> list[ShopRow] {
    rows: list[ShopRow] = [];
    for s in [root --> [?:Shop]] {
        held = [row_of(r) for r in [s <-:At:<-]];
        rows.append(
            ShopRow(
                name=s.name,
                receipts=len(held),
                spent=cents(sum([h.total for h in held])),
                last=max([h.date for h in held]) if held else "",
            ),
        );
    }
    return sorted(rows, key=lambda (x: ShopRow) -> str { key_of(x.name) });
}

impl Book.things(category: str = "") -> list[Line] {
    rows: list[Line] = [];
    for t in [root --> [?:Thing]] {
        if category and t.category != category {
            continue;
        }
        qty = 0.0;
        total = 0.0;
        for r in [t <-:Bought:<-] {
            for e in [edge r ->:Bought:-> t] {
                qty += e.qty;
                total += e.total;
            }
        }
        rows.append(
            Line(
                thing=t.name,
                qty=qty,
                each=cents(total / qty) if qty else 0.0,
                total=cents(total),
                category=t.category,
            ),
        );
    }
    return sorted(rows, key=lambda (x: Line) -> str { key_of(x.thing) });
}

impl Book.spent(month: str = "", by_what: str = "") -> list[Spend] {
    totals: dict[str, float] = {};
    counts: dict[str, set[int]] = {};
    for row in self.receipts(month=month) {
        if by_what == "category" {
            for l in row.lines {
                totals[l.category] = totals.get(l.category, 0.0) + l.total;
                counts[l.category] = counts.get(l.category, set[int]()) | {row.number};
            }
        } else {
            k = row.shop if by_what == "shop" else "total";
            totals[k] = totals.get(k, 0.0) + row.total;
            counts[k] = counts.get(k, set[int]()) | {row.number};
        }
    }
    if by_what == "" and "total" not in totals {
        totals["total"] = 0.0;
        counts["total"] = set[int]();
    }
    rows = [Spend(key=k, total=cents(v), receipts=len(counts[k])) for (k, v) in totals.items()];
    return sorted(rows, key=lambda (x: Spend) -> tuple[float, str] { (-x.total, key_of(x.key)) });
}

impl Book.where(thing: str) -> list[Price] {
    wanted = key_of(thing);
    every = [root --> [?:Thing]];
    picked = [t for t in every if key_of(t.name) == wanted];
    if not picked {
        picked = [t for t in every if wanted and wanted in key_of(t.name)];
    }
    rows: list[Price] = [];
    for t in picked {
        at: dict[str, Price] = {};
        for r in [t <-:Bought:<-] {
            shop = shop_of(r);
            for e in [edge r ->:Bought:-> t] {
                each = cents(e.each or (e.total / e.qty if e.qty else e.total));
                p = at.get(shop);
                at[shop] = Price(
                    thing=t.name,
                    shop=shop,
                    lowest=each if p is None else min(p.lowest, each),
                    highest=each if p is None else max(p.highest, each),
                    times=1 if p is None else p.times + 1,
                    last=r.date if p is None else max(p.last, r.date),
                );
            }
        }
        rows.extend(
            sorted(
                list(at.values()),
                key=lambda (x: Price) -> tuple[float, str] { (x.lowest, key_of(x.shop)) },
            ),
        );
    }
    return rows;
}

impl Book.delete(number: int) -> bool {
    r = self.find(number);
    if r is None {
        return False;
    }
    shops = [r ->:At:->];
    things = [r ->:Bought:->];
    gone: Receipt = r;
    del gone;
    for s in shops {
        if not [s <-:At:<-] {
            del s;
        }
    }
    for t in things {
        if not [t <-:Bought:<-] {
            del t;
        }
    }
    return True;
}
