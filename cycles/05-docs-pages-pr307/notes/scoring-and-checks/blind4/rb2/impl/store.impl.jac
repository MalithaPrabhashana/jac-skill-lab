impl same_name(a: str, b: str) -> bool {
    return " ".join(a.split()).casefold() == " ".join(b.split()).casefold();
}

impl find_shop(called: str) -> Shop | None {
    for s in [root --> [?:Shop]] {
        if same_name(s.name, called) {
            return s;
        }
    }
    return None;
}

impl find_item(called: str) -> Item | None {
    for i in [root --> [?:Item]] {
        if same_name(i.name, called) {
            return i;
        }
    }
    return None;
}

impl find_receipt(wanted: int) -> Receipt | None {
    for s in [root --> [?:Shop]] {
        found = [s ->:Issued:-> [?:Receipt, number == wanted]];
        if found {
            return found[0];
        }
    }
    return None;
}

impl shop_of(r: Receipt) -> Shop {
    return [r <-:Issued:<-][0];
}

impl item_of(l: Line) -> Item {
    return [l ->:Of:->][0];
}

impl receipt_total(r: Receipt) -> int {
    return sum([l.total_cents for l in [r ->:Holds:->]]);
}

impl add_receipt(shop: str, date: str, lines: list[NewLine], photo: str = "") -> Receipt {
    s = find_shop(shop);
    if s is None {
        s = root ++> Shop(name=" ".join(shop.split()));
    }
    r = s +>:Issued:+> Receipt(number=next_number, date=date, photo=photo);
    next_number += 1;
    for nl in lines {
        it = find_item(nl.thing);
        if it is None {
            it = root ++> Item(name=" ".join(nl.thing.split()));
        }
        if nl.category in CATEGORIES {
            it.category = nl.category;
        }
        l = r +>:Holds:+> Line(
            quantity=nl.quantity,
            unit_cents=round(nl.unit_price * 100),
            total_cents=round(nl.total * 100),
        );
        l +>:Of:+> it;
    }
    return r;
}

impl delete_receipt(number: int) -> ReceiptRow | None {
    r = find_receipt(number);
    if r is None {
        return None;
    }
    row = row_of(r);
    s = shop_of(r);
    things: list[Item] = [];
    for l in [r ->:Holds:->] {
        it = item_of(l);
        if it not in things {
            things.append(it);
        }
        del l;
    }
    del r;
    if not [s ->:Issued:->] {
        del s;
    }
    for it in things {
        if not [it <-:Of:<-] {
            del it;
        }
    }
    return row;
}

impl row_of(r: Receipt) -> ReceiptRow {
    return ReceiptRow(
        number=r.number,
        date=r.date,
        shop=shop_of(r).name,
        lines=len([r ->:Holds:->]),
        total=receipt_total(r) / 100,
    );
}

impl all_receipts(month: str = "") -> list[ReceiptRow] {
    rows: list[ReceiptRow] = [];
    for s in [root --> [?:Shop]] {
        for r in [s ->:Issued:->] {
            if r.date.startswith(month) {
                rows.append(row_of(r));
            }
        }
    }
    return sorted(rows, key=lambda (x: ReceiptRow) -> tuple[str, int] { (x.date, x.number) });
}

impl all_shops -> list[ShopRow] {
    rows: list[ShopRow] = [];
    for s in [root --> [?:Shop]] {
        made = [s ->:Issued:->];
        rows.append(
            ShopRow(
                name=s.name, receipts=len(made), spent=sum([receipt_total(r) for r in made]) / 100
            ),
        );
    }
    return sorted(rows, key=lambda (x: ShopRow) -> str { x.name.casefold() });
}

impl spent(month: str = "", group: str = "") -> list[SpendRow] {
    totals: dict[str, int] = {};
    for s in [root --> [?:Shop]] {
        for r in [s ->:Issued:->] {
            if not r.date.startswith(month) {
                continue;
            }
            for l in [r ->:Holds:->] {
                label = "total";
                if group == "shop" {
                    label = s.name;
                } elif group == "category" {
                    label = item_of(l).category;
                }
                totals[label] = totals.get(label, 0) + l.total_cents;
            }
        }
    }
    if group == "category" {
        for c in CATEGORIES {
            totals[c] = totals.get(c, 0);
        }
    }
    rows = [SpendRow(label=k, total=v / 100) for (k, v) in totals.items()];
    return sorted(rows, key=lambda (x: SpendRow) -> tuple[float, str] { (-x.total, x.label) });
}

impl all_things -> list[ThingRow] {
    rows = [
        ThingRow(name=i.name, category=i.category, times=len([i <-:Of:<-]))
        for i in [root --> [?:Item]]
    ];
    return sorted(rows, key=lambda (x: ThingRow) -> str { x.name.casefold() });
}

impl matching_items(thing: str) -> list[Item] {
    exact = find_item(thing);
    if exact is not None {
        return [exact];
    }
    wanted = " ".join(thing.split()).casefold();
    if not wanted {
        return [];
    }
    found = [i for i in [root --> [?:Item]] if wanted in i.name.casefold()];
    return sorted(found, key=lambda (i: Item) -> str { i.name.casefold() });
}

impl where(thing: str) -> list[ThingPlaces] {
    result: list[ThingPlaces] = [];
    for it in matching_items(thing) {
        prices: dict[str, list[int]] = {};
        for l in [it <-:Of:<-] {
            r = [l <-:Holds:<-][0];
            name = shop_of(r).name;
            prices[name] = prices.get(name, []) + [l.unit_cents];
        }
        places = [
            PlaceRow(shop=k, lowest=min(v) / 100, highest=max(v) / 100, times=len(v))
            for (k, v) in prices.items()
        ];
        places = sorted(
            places, key=lambda (p: PlaceRow) -> tuple[float, str] { (p.lowest, p.shop) }
        );
        result.append(ThingPlaces(thing=it.name, category=it.category, places=places));
    }
    return result;
}

impl lines_bought(
    month: str = "", shop: str = "", category: str = "", thing: str = "", receipt: int = 0
) -> list[LineRow] {
    wanted_things = matching_items(thing) if thing else [];
    rows: list[LineRow] = [];
    for s in [root --> [?:Shop]] {
        if shop and not same_name(s.name, shop) {
            continue;
        }
        for r in [s ->:Issued:->] {
            if not r.date.startswith(month) or (receipt and r.number != receipt) {
                continue;
            }
            for l in [r ->:Holds:->] {
                it = item_of(l);
                if (category and it.category != category) or (thing and it not in wanted_things) {
                    continue;
                }
                rows.append(
                    LineRow(
                        receipt=r.number,
                        date=r.date,
                        shop=s.name,
                        thing=it.name,
                        category=it.category,
                        quantity=l.quantity,
                        unit_price=l.unit_cents / 100,
                        total=l.total_cents / 100,
                    ),
                );
            }
        }
    }
    return sorted(rows, key=lambda (x: LineRow) -> tuple[str, int] { (x.date, x.receipt) });
}

impl clear {
    for s in [root --> [?:Shop]] {
        for r in [s ->:Issued:->] {
            for l in [r ->:Holds:->] {
                del l;
            }
            del r;
        }
        del s;
    }
    for it in [root --> [?:Item]] {
        del it;
    }
    next_number = 1;
}

impl load(path: str) {
    clear();
    if not os.path.exists(path) {
        return;
    }
    try {
        with open(path, encoding="utf-8") as f {
            data: dict[str, any] = json.load(f);
        }
        categories: dict[str, str] = {};
        for it in data.get("things", []) {
            categories[str(it["name"])] = str(it.get("category", "other"));
        }
        top = 0;
        for rec in data.get("receipts", []) {
            lines = [
                NewLine(
                    thing=str(ln["thing"]),
                    quantity=float(ln["quantity"]),
                    unit_price=int(ln["unit_cents"]) / 100,
                    total=int(ln["total_cents"]) / 100,
                    category=categories.get(str(ln["thing"]), "other"),
                )
                for ln in rec["lines"]
            ];
            next_number = int(rec["number"]);
            add_receipt(str(rec["shop"]), str(rec["date"]), lines, str(rec.get("photo", "")));
            top = max(top, int(rec["number"]));
        }
        next_number = max(top + 1, int(data.get("next_number", 1)));
    } except (ValueError, KeyError, TypeError, AttributeError) as e {
        clear();
        raise StoreError(f"{path} is not a Receiptbox file that can be read ({e})");
    } except OSError as e {
        raise StoreError(f"{path} can't be read: {e.strerror}");
    }
}

impl save(path: str) {
    things: list[dict[str, any]] = [];
    for it in [root --> [?:Item]] {
        things.append({"name": it.name, "category": it.category});
    }
    receipts: list[dict[str, any]] = [];
    for s in [root --> [?:Shop]] {
        for r in [s ->:Issued:->] {
            lines: list[dict[str, any]] = [];
            for l in [r ->:Holds:->] {
                lines.append({
                    "thing": item_of(l).name,
                    "quantity": l.quantity,
                    "unit_cents": l.unit_cents,
                    "total_cents": l.total_cents,
                });
            }
            receipts.append({
                "number": r.number,
                "shop": s.name,
                "date": r.date,
                "photo": r.photo,
                "lines": lines,
            });
        }
    }
    receipts = sorted(receipts, key=lambda (x: dict[str, any]) -> int { int(x["number"]) });
    data = {"next_number": next_number, "things": things, "receipts": receipts};
    temp = path + ".tmp";
    try {
        with open(temp, "w", encoding="utf-8") as f {
            json.dump(data, f, indent=2);
            f.write("\n");
        }
        os.replace(temp, path);
    } except OSError as e {
        raise StoreError(f"{path} can't be written: {e.strerror}");
    }
}
