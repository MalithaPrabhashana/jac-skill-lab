impl key_of(name: str) -> str {
    return " ".join(name.lower().split());
}

impl cents(x: float) -> int {
    return int(round(x * 100));
}

impl money(c: int) -> str {
    sign = "-" if c < 0 else "";
    return f"{sign}{abs(c) // 100}.{abs(c) % 100:02d}";
}

impl find_shop(called: str) -> Shop | None {
    for s in [root --> [?:Shop]] {
        if key_of(s.name) == key_of(called) {
            return s;
        }
    }
    return None;
}

impl find_thing(called: str) -> Thing | None {
    for t in [root --> [?:Thing]] {
        if key_of(t.name) == key_of(called) {
            return t;
        }
    }
    return None;
}

impl shop_of(r: Receipt) -> Shop {
    return [r <-:Issued:<-][0];
}

impl all_receipts -> list[Receipt] {
    found: list[Receipt] = [];
    for s in [root --> [?:Shop]] {
        found.extend([s ->:Issued:->]);
    }
    return sorted(found, key=lambda (r: Receipt) -> tuple[str, int] { (r.date, r.number) });
}

impl find_receipt(number: int) -> Receipt {
    for r in all_receipts() {
        if r.number == number {
            return r;
        }
    }
    raise NotFound(f"there is no receipt {number}: `receiptbox receipts` lists them");
}

impl in_month(r: Receipt, month: str) -> bool {
    return month == "" or r.date.startswith(month + "-");
}

impl add_receipt(read: ReadReceipt, photo: str = "") -> Receipt {
    shop_name = " ".join(read.shop.split()) or "Unknown shop";
    shop = find_shop(shop_name);
    if shop is None {
        shop = root ++> Shop(name=shop_name);
    }
    r = shop +>:Issued:+> Receipt(number=next_number, date=read.date.strip(), photo=photo);
    next_number += 1;
    for b in read.lines {
        name = " ".join(b.thing.split());
        if name == "" {
            continue;
        }
        thing = find_thing(name);
        if thing is None {
            thing = root ++> Thing(name=name, category=b.category.name.lower());
        }
        qty = b.qty if b.qty > 0 else 1.0;
        unit = cents(b.unit_price);
        amount = cents(b.amount);
        if amount == 0 and unit != 0 {
            amount = int(round(qty * unit));
        }
        if unit == 0 and amount != 0 {
            unit = int(round(amount / qty));
        }
        r +>:Line(qty=qty, unit=unit, amount=amount):+> thing;
    }
    return r;
}

impl receipt_row(r: Receipt) -> ReceiptRow {
    lines: list[LineRow] = [];
    for e in [edge r ->:Line:->] {
        t: Thing = [e -->][0];
        lines.append(
            LineRow(thing=t.name, category=t.category, qty=e.qty, unit=e.unit, amount=e.amount)
        );
    }
    return ReceiptRow(
        number=r.number,
        shop=shop_of(r).name,
        date=r.date,
        photo=r.photo,
        lines=lines,
        cents=sum([l.amount for l in lines]),
    );
}

impl receipts(month: str = "") -> list[ReceiptRow] {
    return [receipt_row(r) for r in all_receipts() if in_month(r, month)];
}

impl shops -> list[ShopRow] {
    rows: list[ShopRow] = [];
    for s in [root --> [?:Shop]] {
        kept = [receipt_row(r) for r in [s ->:Issued:->]];
        rows.append(ShopRow(name=s.name, receipts=len(kept), cents=sum([k.cents for k in kept])));
    }
    return sorted(rows, key=lambda (row: ShopRow) -> str { key_of(row.name) });
}

impl spent(month: str = "", group: str = "") -> list[Total] {
    totals: dict[str, int] = {};
    for row in receipts(month) {
        if group == "shop" {
            totals[row.shop] = totals.get(row.shop, 0) + row.cents;
        } elif group == "category" {
            for l in row.lines {
                totals[l.category] = totals.get(l.category, 0) + l.amount;
            }
        } else {
            totals["all"] = totals.get("all", 0) + row.cents;
        }
    }
    if group == "" and len(totals) == 0 {
        totals["all"] = 0;
    }
    rows = [Total(key=k, cents=v) for (k, v) in totals.items()];
    return sorted(rows, key=lambda (t: Total) -> tuple[int, str] { (-t.cents, t.key) });
}

impl matching_things(called: str) -> list[Thing] {
    wanted = key_of(called);
    things = [root --> [?:Thing]];
    exact = [t for t in things if key_of(t.name) == wanted];
    if exact {
        return exact;
    }
    return sorted(
        [t for t in things if wanted in key_of(t.name)],
        key=lambda (t: Thing) -> str { key_of(t.name) },
    );
}

impl where(called: str) -> list[PriceRow] {
    if key_of(called) == "" {
        raise NotFound("name a thing: `receiptbox where milk`");
    }
    things = matching_things(called);
    if not things {
        raise NotFound(
            f"nothing called '{called}' was bought: `receiptbox receipts --lines` shows what was"
        );
    }
    rows: list[PriceRow] = [];
    for t in things {
        paid: dict[str, list[int]] = {};
        for e in [edge t <-:Line:<-] {
            r: Receipt = [e <--][0];
            shop = shop_of(r).name;
            paid[shop] = paid.get(shop, []) + [e.unit];
        }
        found = [
            PriceRow(thing=t.name, shop=s, lowest=min(u), highest=max(u), times=len(u))
            for (s, u) in paid.items()
        ];
        rows.extend(
            sorted(found, key=lambda (p: PriceRow) -> tuple[int, str] { (p.lowest, p.shop) })
        );
    }
    return rows;
}

impl delete_receipt(number: int) -> ReceiptRow {
    r = find_receipt(number);
    gone = receipt_row(r);
    shop = shop_of(r);
    things = [r ->:Line:->];
    del r;
    if len([shop ->:Issued:->]) == 0 {
        del shop;
    }
    for t in things {
        if len([t <-:Line:<-]) == 0 {
            del t;
        }
    }
    return gone;
}

impl load(path: str = DATA_FILE) {
    for n in [root -->] {
        root del --> n;
    }
    next_number = 1;
    if not os.path.exists(path) {
        return;
    }
    try {
        with open(path) as f {
            kept = json.load(f);
        }
        for t in kept["things"] {
            root ++> Thing(name=str(t["name"]), category=str(t["category"]));
        }
        for k in kept["receipts"] {
            shop_name = str(k["shop"]);
            shop = find_shop(shop_name);
            if shop is None {
                shop = root ++> Shop(name=shop_name);
            }
            r = shop +>:Issued:+> Receipt(
                number=int(k["number"]), date=str(k["date"]), photo=str(k["photo"])
            );
            for l in k["lines"] {
                thing = find_thing(str(l["thing"]));
                if thing is None {
                    thing = root ++> Thing(name=str(l["thing"]));
                }
                r +>:Line(
                    qty=float(l["qty"]), unit=int(l["unit"]), amount=int(l["amount"])
                ):+> thing;
            }
        }
        next_number = int(kept["next_number"]);
    } except (ValueError, KeyError, TypeError) as e {
        raise BadData(f"{path} is not a file receiptbox can read ({type(e).__name__}: {e})");
    }
}

impl save(path: str = DATA_FILE) {
    kept: dict[str, any] = {
        "version": 1,
        "next_number": next_number,
        "things": [{"name": t.name, "category": t.category} for t in [root --> [?:Thing]]],
        "receipts": [
            {
                "number": row.number,
                "shop": row.shop,
                "date": row.date,
                "photo": row.photo,
                "lines": [
                    {"thing": l.thing, "qty": l.qty, "unit": l.unit, "amount": l.amount}
                    for l in row.lines
                ],
            }
            for row in receipts()
        ],
    };
    temp = path + ".tmp";
    with open(temp, "w") as f {
        json.dump(kept, f, indent=2);
        f.write("\n");
    }
    os.replace(temp, path);
}
