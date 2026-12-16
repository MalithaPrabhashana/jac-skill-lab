impl book_of -> Book {
    found = [root --> [?:Book]];
    if found {
        return found[0];
    }
    return root ++> Book();
}

impl key_of(name: str) -> str {
    return " ".join(name.lower().split());
}

impl money(cents: int) -> str {
    sign = "-" if cents < 0 else "";
    whole = abs(cents);
    return f"{sign}{whole // 100}.{whole % 100:02d}";
}

impl cents_of(amount: float) -> int {
    return int(round(amount * 100));
}

impl month_ok(month: str) -> bool {
    return re.fullmatch(r"\d{4}-(0[1-9]|1[0-2])", month) is not None;
}

impl find_shop(name: str) -> Shop | None {
    wanted = key_of(name);
    for s in [root --> [?:Shop]] {
        if key_of(s.name) == wanted {
            return s;
        }
    }
    return None;
}

impl find_thing(name: str) -> Thing | None {
    wanted = key_of(name);
    for t in [root --> [?:Thing]] {
        if key_of(t.name) == wanted {
            return t;
        }
    }
    return None;
}

impl find_receipt(wanted: int) -> Receipt {
    found = [root --> [?:Receipt, number == wanted]];
    if not found {
        raise NotFound(f"there is no receipt {wanted}");
    }
    return found[0];
}

impl add_receipt(
    shop: str, date: str, lines: list[Bought], photo: str = "", digest: str = ""
) -> Receipt {
    book = book_of();
    place = find_shop(shop);
    if place is None {
        place = root ++> Shop(name=" ".join(shop.split()));
    }
    r = root ++> Receipt(number=book.next_number, date=date.strip(), photo=photo, digest=digest);
    book.next_number += 1;
    r +>:At:+> place;
    for b in lines {
        thing = find_thing(b.thing);
        if thing is None {
            thing = root ++> Thing(name=" ".join(b.thing.split()), category=b.category);
        } elif thing.category == Category.OTHER {
            thing.category = b.category;
        }
        ln = r +>:Holds:+> Line(qty=b.qty, price=b.price, amount=b.amount);
        ln +>:Of:+> thing;
    }
    return r;
}

impl delete_receipt(number: int) -> list[str] {
    r = find_receipt(number);
    place = shop_of(r);
    gone: list[str] = [];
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
    if not [place <-:At:<-] {
        gone.append(f"shop {place.name}");
        del place;
    }
    for t in things {
        if not [t <-:Of:<-] {
            gone.append(f"thing {t.name}");
            del t;
        }
    }
    return gone;
}

impl shop_of(r: Receipt) -> Shop {
    return [r ->:At:->][0];
}

impl total_of(r: Receipt) -> int {
    return sum([ln.amount for ln in [r ->:Holds:->]]);
}

impl all_receipts -> list[Receipt] {
    return sorted(
        [root --> [?:Receipt]], key=lambda (r: Receipt) -> tuple[str, int] { (r.date, r.number) }
    );
}

impl receipt_rows -> list[ReceiptRow] {
    return [
        ReceiptRow(
            number=r.number,
            date=r.date,
            shop=shop_of(r).name,
            items=len([r ->:Holds:->]),
            total=total_of(r),
            photo=r.photo,
        )
        for r in all_receipts()
    ];
}

impl shop_rows -> list[ShopRow] {
    rows: list[ShopRow] = [];
    for s in [root --> [?:Shop]] {
        visits = [s <-:At:<-];
        rows.append(
            ShopRow(name=s.name, receipts=len(visits), spent=sum([total_of(r) for r in visits]))
        );
    }
    return sorted(rows, key=lambda (row: ShopRow) -> str { key_of(row.name) });
}

impl thing_rows -> list[ThingRow] {
    rows = [
        ThingRow(name=t.name, category=t.category.name.lower(), times=len([t <-:Of:<-]))
        for t in [root --> [?:Thing]]
    ];
    return sorted(rows, key=lambda (row: ThingRow) -> str { key_of(row.name) });
}

impl line_rows(
    month: str = "", shop: str = "", category: str = "", thing: str = ""
) -> list[LineRow] {
    rows: list[LineRow] = [];
    for r in all_receipts() {
        if month and not r.date.startswith(month) {
            continue;
        }
        place = shop_of(r);
        if shop and key_of(shop) not in key_of(place.name) {
            continue;
        }
        for ln in [r ->:Holds:->] {
            t = [ln ->:Of:->][0];
            if category and t.category.name.lower() != category.strip().lower() {
                continue;
            }
            if thing and key_of(thing) not in key_of(t.name) {
                continue;
            }
            rows.append(
                LineRow(
                    receipt=r.number,
                    date=r.date,
                    shop=place.name,
                    thing=t.name,
                    category=t.category.name.lower(),
                    qty=ln.qty,
                    price=ln.price,
                    amount=ln.amount,
                ),
            );
        }
    }
    return rows;
}

impl spent_rows(month: str = "", group: str = "") -> list[SumRow] {
    sums: dict[str, int] = {};
    for row in line_rows(month=month) {
        label = "all";
        if group == "shop" {
            label = row.shop;
        } elif group == "category" {
            label = row.category;
        }
        sums[label] = sums.get(label, 0) + row.amount;
    }
    rows = [SumRow(label=k, amount=v) for (k, v) in sums.items()];
    return sorted(rows, key=lambda (row: SumRow) -> tuple[int, str] { (-row.amount, row.label) });
}

impl matching_things(name: str) -> list[Thing] {
    exact = find_thing(name);
    if exact is not None {
        return [exact];
    }
    wanted = key_of(name);
    if not wanted {
        return [];
    }
    return sorted(
        [t for t in [root --> [?:Thing]] if wanted in key_of(t.name)],
        key=lambda (t: Thing) -> str { key_of(t.name) },
    );
}

impl price_rows(name: str) -> list[PriceRow] {
    things = matching_things(name);
    if not things {
        raise NotFound(f"nothing called '{name}' has been bought");
    }
    rows: list[PriceRow] = [];
    for t in things {
        paid = [(shop_of([ln <-:Holds:<-][0]).name, ln.price) for ln in [t <-:Of:<-]];
        places: list[str] = [];
        for (place, _) in paid {
            if place not in places {
                places.append(place);
            }
        }
        found = [
            PriceRow(
                thing=t.name,
                shop=place,
                lowest=min([p for (s, p) in paid if s == place]),
                highest=max([p for (s, p) in paid if s == place]),
                times=len([p for (s, p) in paid if s == place]),
            )
            for place in places
        ];
        rows.extend(
            sorted(found, key=lambda (row: PriceRow) -> tuple[int, str] { (row.lowest, row.shop) })
        );
    }
    return rows;
}

impl data_path -> str {
    return os.path.join(os.getcwd(), DATA_FILE);
}

impl load(path: str = "") {
    where_ = path or data_path();
    forget();
    if not os.path.exists(where_) {
        return;
    }
    try {
        with open(where_, "r", encoding="utf-8") as f {
            data: dict[str, any] = json.load(f);
        }
        book = book_of();
        book.next_number = int(data["next_number"]);
        for item in data["things"] {
            root ++> Thing(name=str(item["name"]), category=Category[str(item["category"])]);
        }
        for item in data["receipts"] {
            place = find_shop(str(item["shop"]));
            if place is None {
                place = root ++> Shop(name=str(item["shop"]));
            }
            r = root ++> Receipt(
                number=int(item["number"]),
                date=str(item["date"]),
                photo=str(item.get("photo", "")),
                digest=str(item.get("digest", "")),
            );
            r +>:At:+> place;
            for entry_ in item["lines"] {
                thing = find_thing(str(entry_["thing"]));
                if thing is None {
                    raise KeyError(str(entry_["thing"]));
                }
                ln = r +>:Holds:+> Line(
                    qty=float(entry_["qty"]),
                    price=int(entry_["price"]),
                    amount=int(entry_["amount"]),
                );
                ln +>:Of:+> thing;
            }
        }
    } except (ValueError, KeyError, TypeError) as e {
        raise BadFile(f"{where_} is not a Receiptbox file that can be read ({e})");
    } except OSError as e {
        raise BadFile(f"{where_} can't be read: {e.strerror}");
    }
}

impl save(path: str = "") {
    where_ = path or data_path();
    receipts: list[dict[str, any]] = [];
    for r in all_receipts() {
        lines: list[dict[str, any]] = [];
        for ln in [r ->:Holds:->] {
            lines.append({
                "thing": [ln ->:Of:->][0].name,
                "qty": ln.qty,
                "price": ln.price,
                "amount": ln.amount,
            });
        }
        receipts.append({
            "number": r.number,
            "date": r.date,
            "shop": shop_of(r).name,
            "photo": r.photo,
            "digest": r.digest,
            "lines": lines,
        });
    }
    things = [{"name": t.name, "category": t.category.name} for t in [root --> [?:Thing]]];
    data = {"next_number": book_of().next_number, "things": things, "receipts": receipts};
    temp = where_ + ".tmp";
    try {
        with open(temp, "w", encoding="utf-8") as f {
            json.dump(data, f, indent=2);
        }
        os.replace(temp, where_);
    } except OSError as e {
        raise BadFile(f"{where_} can't be written: {e.strerror}");
    }
}

impl receipt_with(wanted: str) -> Receipt | None {
    if not wanted {
        return None;
    }
    found = [root --> [?:Receipt, digest == wanted]];
    return found[0] if found else None;
}

impl forget {
    for r in [root --> [?:Receipt]] {
        for ln in [r ->:Holds:->] {
            del ln;
        }
        del r;
    }
    for s in [root --> [?:Shop]] {
        del s;
    }
    for t in [root --> [?:Thing]] {
        del t;
    }
    for b in [root --> [?:Book]] {
        del b;
    }
}
