impl key_of(name: str) -> str {
    return " ".join(name.lower().split());
}

impl cents(amount: float) -> int {
    return int(round(amount * 100));
}

impl check_date(text: str) -> str {
    day = text.strip();
    if not re.fullmatch(r"\d{4}-\d{2}-\d{2}", day) {
        raise BadData(f"'{text}' is not a date as YYYY-MM-DD");
    }
    try {
        date.fromisoformat(day);
    } except ValueError {
        raise BadData(f"'{text}' is no day of the calendar");
    }
    return day;
}

impl shop_named(name: str) -> Shop | None {
    k = key_of(name);
    found = [root --> [?:Shop, key == k]];
    return found[0] if found else None;
}

impl thing_named(name: str) -> Thing | None {
    k = key_of(name);
    found = [root --> [?:Thing, key == k]];
    return found[0] if found else None;
}

impl add_receipt(r: ReceiptIn, photo: str = "") -> Receipt {
    made = keep(next_number, r, photo);
    return made;
}

impl same_receipt(r: ReceiptIn) -> Receipt | None {
    s = shop_named(r.shop);
    if s is None {
        return None;
    }
    wanted = sorted([(key_of(l.thing), cents(l.price)) for l in r.lines]);
    for kept in receipts_at(s) {
        if kept.date != r.date.strip() {
            continue;
        }
        have = sorted([(thing_of(l).key, l.price) for l in lines_of(kept)]);
        if have == wanted {
            return kept;
        }
    }
    return None;
}

impl all_receipts -> list[Receipt] {
    return sorted(
        [root --> [?:Receipt]], key=lambda (r: Receipt) -> tuple[str, int] { (r.date, r.number) }
    );
}

impl all_shops -> list[Shop] {
    return sorted([root --> [?:Shop]], key=lambda (s: Shop) -> str { s.key });
}

impl all_things -> list[Thing] {
    return sorted([root --> [?:Thing]], key=lambda (t: Thing) -> str { t.key });
}

impl find_receipt(wanted: int) -> Receipt {
    found = [root --> [?:Receipt, number == wanted]];
    if not found {
        raise NotFound(f"there is no receipt {wanted}");
    }
    return found[0];
}

impl shop_of(r: Receipt) -> Shop {
    return [r ->:BoughtAt:->][0];
}

impl lines_of(r: Receipt) -> list[Line] {
    return [r ->:Holds:->];
}

impl thing_of(l: Line) -> Thing {
    return [l ->:Of:->][0];
}

impl receipts_at(s: Shop) -> list[Receipt] {
    return [s <-:BoughtAt:<-];
}

impl lines_of_thing(t: Thing) -> list[Line] {
    return [t <-:Of:<-];
}

impl receipt_of(l: Line) -> Receipt {
    return [l <-:Holds:<-][0];
}

impl total_of(r: Receipt) -> int {
    return sum([l.price for l in lines_of(r)]);
}

impl delete_receipt(number: int) -> Removed {
    r = find_receipt(number);
    gone = Removed(number=number);
    s = shop_of(r);
    touched: list[Thing] = [];
    for l in lines_of(r) {
        t = thing_of(l);
        if t not in touched {
            touched.append(t);
        }
        line = l;
        del line;
    }
    del r;
    if not receipts_at(s) {
        gone.shops.append(s.name);
        del s;
    }
    for t in touched {
        if not lines_of_thing(t) {
            gone.things.append(t.name);
            thing = t;
            del thing;
        }
    }
    return gone;
}

impl keep(number: int, r: ReceiptIn, photo: str) -> Receipt {
    shop_name = " ".join(r.shop.split());
    if not shop_name {
        raise BadData("the receipt names no shop");
    }
    day = check_date(r.date);
    if not r.lines {
        raise BadData("the receipt has no lines");
    }
    for l in r.lines {
        if not l.thing.strip() {
            raise BadData("a line names no thing");
        }
        if l.quantity <= 0 {
            raise BadData(f"'{l.thing}' has a quantity of {l.quantity}");
        }
    }
    s = shop_named(shop_name);
    if s is None {
        s = root ++> Shop(name=shop_name, key=key_of(shop_name));
    }
    made = root ++> Receipt(number=number, date=day, photo=photo);
    made +>:BoughtAt:+> s;
    for l in r.lines {
        thing_name = " ".join(l.thing.split());
        t = thing_named(thing_name);
        if t is None {
            t = root ++> Thing(name=thing_name, key=key_of(thing_name), category=l.category);
        }
        line = made +>:Holds:+> Line(
            quantity=l.quantity, unit=cents(l.unit_price), price=cents(l.price)
        );
        line +>:Of:+> t;
    }
    if number >= next_number {
        next_number = number + 1;
    }
    return made;
}

impl forget {
    for r in [root --> [?:Receipt]] {
        for l in lines_of(r) {
            line = l;
            del line;
        }
        receipt = r;
        del receipt;
    }
    for s in [root --> [?:Shop]] {
        shop = s;
        del shop;
    }
    for t in [root --> [?:Thing]] {
        thing = t;
        del thing;
    }
    next_number = 1;
}

impl load(path: str) {
    forget();
    if not os.path.exists(path) {
        return;
    }
    try {
        with open(path, "r", encoding="utf-8") as f {
            data = json.load(f);
        }
        for kept in data["receipts"] {
            lines = [
                LineIn(
                    thing=str(l["thing"]),
                    quantity=float(l["quantity"]),
                    unit_price=int(l["unit"]) / 100,
                    price=int(l["price"]) / 100,
                    category=Category[str(l["category"]).upper()],
                )
                for l in kept["lines"]
            ];
            keep(
                int(kept["number"]),
                ReceiptIn(shop=str(kept["shop"]), date=str(kept["date"]), lines=lines),
                str(kept.get("photo", "")),
            );
        }
        n = int(data["next"]);
        if n > next_number {
            next_number = n;
        }
    } except BadData as e {
        raise BadData(f"{path} holds a receipt that is not right: {e}");
    } except Exception as e {
        raise BadData(f"{path} is not a Receiptbox file ({type(e).__name__}: {e})");
    }
}

impl save(path: str) {
    receipts: list[dict[str, any]] = [];
    for r in sorted([root --> [?:Receipt]], key=lambda (r: Receipt) -> int { r.number }) {
        lines: list[dict[str, any]] = [];
        for l in lines_of(r) {
            t = thing_of(l);
            lines.append({
                "thing": t.name,
                "category": t.category.name.lower(),
                "quantity": l.quantity,
                "unit": l.unit,
                "price": l.price,
            });
        }
        receipts.append({
            "number": r.number,
            "shop": shop_of(r).name,
            "date": r.date,
            "photo": r.photo,
            "lines": lines,
        });
    }
    data: dict[str, any] = {"next": next_number, "receipts": receipts};
    fresh = path + ".tmp";
    with open(fresh, "w", encoding="utf-8") as f {
        json.dump(data, f, indent=2);
        f.write("\n");
    }
    os.replace(fresh, path);
}
