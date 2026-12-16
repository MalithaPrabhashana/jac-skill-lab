impl name_key(text: str) -> str {
    return " ".join(text.strip().lower().split());
}

impl money(x: float) -> float {
    return round(x + 0.0, 2);
}

impl unit_price(l: Line) -> float {
    if l.qty <= 0 {
        return money(l.price);
    }
    return money(l.price / l.qty);
}

impl load_box(path: str = DATA_FILE) {
    for old in [root --> [?:Receipt]] {
        delete_receipt(old.number);
    }
    next_number = 1;
    if not os.path.exists(path) {
        return;
    }
    with open(path, encoding="utf-8") as f {
        kept = json.load(f);
    }
    receipts: list[any] = kept.get("receipts", []);
    top = 0;
    for r in receipts {
        lines: list[ReadLine] = [];
        for l in r.get("lines", []) {
            lines.append(
                ReadLine(
                    thing=str(l["thing"]),
                    qty=float(l["qty"]),
                    price=float(l["price"]),
                    category=Category[str(l.get("category", "other")).upper()],
                ),
            );
        }
        next_number = int(r["number"]);
        add_receipt(
            Reading(shop=str(r["shop"]), date=str(r["date"]), lines=lines),
            photo=str(r.get("photo", "")),
        );
        top = max(top, int(r["number"]));
    }
    next_number = max(int(kept.get("next", 1)), top + 1);
}

impl save_box(path: str = DATA_FILE) {
    receipts: list[dict[str, any]] = [];
    for r in sorted([root --> [?:Receipt]], key=lambda (x: Receipt) -> int { x.number }) {
        lines: list[dict[str, any]] = [];
        for l in [r ->:Holds:->] {
            for t in [l ->:Of:->] {
                lines.append({
                    "thing": t.name,
                    "category": t.category,
                    "qty": l.qty,
                    "price": l.price,
                });
            }
        }
        receipts.append({
            "number": r.number,
            "shop": receipt_shop(r),
            "date": r.date,
            "photo": r.photo,
            "lines": lines,
        });
    }
    temp = path + ".tmp";
    with open(temp, "w", encoding="utf-8") as f {
        json.dump({"next": next_number, "receipts": receipts}, f, indent=2);
    }
    os.replace(temp, path);
}

impl add_receipt(reading: Reading, photo: str = "") -> Receipt {
    shop_key = name_key(reading.shop);
    found_shops = [root --> [?:Shop, key == shop_key]];
    shop = found_shops[0]
        if found_shops
        else root ++> Shop(name=reading.shop.strip(), key=shop_key);
    r = root ++> Receipt(number=next_number, date=reading.date, photo=photo);
    next_number += 1;
    r +>:At:+> shop;
    for rl in reading.lines {
        thing_key = name_key(rl.thing);
        found_things = [root --> [?:Thing, key == thing_key]];
        thing = found_things[0]
            if found_things
            else root ++> Thing(
                name=rl.thing.strip(), key=thing_key, category=rl.category.name.lower()
            );
        line = r +>:Holds:+> Line(qty=rl.qty, price=money(rl.price));
        line +>:Of:+> thing;
    }
    return r;
}

impl find_receipt(num: int) -> Receipt | None {
    found = [root --> [?:Receipt, number == num]];
    return found[0] if found else None;
}

impl receipt_total(r: Receipt) -> float {
    return money(sum([l.price for l in [r ->:Holds:->]]));
}

impl receipt_shop(r: Receipt) -> str {
    shops = [r ->:At:->];
    return shops[0].name if shops else "";
}

impl shops_list -> list[ShopRow] {
    rows: list[ShopRow] = [];
    for s in [root --> [?:Shop]] {
        bought = [s <-:At:<-];
        rows.append(
            ShopRow(
                name=s.name,
                receipts=len(bought),
                spent=money(sum([receipt_total(r) for r in bought])),
            ),
        );
    }
    return sorted(rows, key=lambda (x: ShopRow) -> str { x.name.lower() });
}

impl receipts_list(month: str = "") -> list[ReceiptRow] {
    rows: list[ReceiptRow] = [];
    for r in [root --> [?:Receipt]] {
        if r.date.startswith(month) {
            rows.append(
                ReceiptRow(
                    number=r.number,
                    shop=receipt_shop(r),
                    date=r.date,
                    items=len([r ->:Holds:->]),
                    total=receipt_total(r),
                ),
            );
        }
    }
    return sorted(rows, key=lambda (x: ReceiptRow) -> tuple[str, int] { (x.date, x.number) });
}

impl receipt_lines(num: int) -> list[LineRow] | None {
    r = find_receipt(num);
    if r is None {
        return None;
    }
    rows: list[LineRow] = [];
    for l in [r ->:Holds:->] {
        for t in [l ->:Of:->] {
            rows.append(LineRow(thing=t.name, category=t.category, qty=l.qty, price=l.price));
        }
    }
    return rows;
}

impl spending(month: str = "", group: str = "") -> Spending {
    parts: dict[str, float] = {};
    total = 0.0;
    for r in [root --> [?:Receipt]] {
        if not r.date.startswith(month) {
            continue;
        }
        for l in [r ->:Holds:->] {
            total += l.price;
            name = "";
            if group == "shop" {
                name = receipt_shop(r);
            } elif group == "category" {
                for t in [l ->:Of:->] {
                    name = t.category;
                }
            }
            if group {
                parts[name] = parts.get(name, 0.0) + l.price;
            }
        }
    }
    shares = [Share(name=k, spent=money(v)) for (k, v) in parts.items()];
    return Spending(
        month=month,
        group=group,
        total=money(total),
        shares=sorted(shares, key=lambda (x: Share) -> float { -x.spent }),
    );
}

impl where_bought(called: str) -> list[WhereBought] {
    wanted = name_key(called);
    things = [root --> [?:Thing, key == wanted]];
    if not things {
        things = [t for t in [root --> [?:Thing]] if wanted in t.key];
    }
    found: list[WhereBought] = [];
    for t in sorted(things, key=lambda (x: Thing) -> str { x.key }) {
        prices: dict[str, list[float]] = {};
        for l in [t <-:Of:<-] {
            for r in [l <-:Holds:<-] {
                shop = receipt_shop(r);
                prices[shop] = prices.get(shop, []) + [unit_price(l)];
            }
        }
        paid = [
            PricePaid(shop=s, lowest=min(p), highest=max(p), times=len(p))
            for (s, p) in prices.items()
        ];
        found.append(
            WhereBought(
                thing=t.name, shops=sorted(paid, key=lambda (x: PricePaid) -> float { x.lowest })
            ),
        );
    }
    return found;
}

impl delete_receipt(num: int) -> bool {
    r = find_receipt(num);
    if r is None {
        return False;
    }
    shops = [r ->:At:->];
    things: list[Thing] = [];
    for l in [r ->:Holds:->] {
        for t in [l ->:Of:->] {
            if t not in things {
                things.append(t);
            }
        }
        line: Line = l;
        del line;
    }
    gone: Receipt = r;
    del gone;
    for s in shops {
        if not [s <-:At:<-] {
            shop: Shop = s;
            del shop;
        }
    }
    for t in things {
        if not [t <-:Of:<-] {
            thing: Thing = t;
            del thing;
        }
    }
    return True;
}

impl things_list -> list[ThingRow] {
    rows = [
        ThingRow(name=t.name, category=t.category, times=len([t <-:Of:<-]))
        for t in [root --> [?:Thing]]
    ];
    return sorted(rows, key=lambda (x: ThingRow) -> str { x.name });
}
