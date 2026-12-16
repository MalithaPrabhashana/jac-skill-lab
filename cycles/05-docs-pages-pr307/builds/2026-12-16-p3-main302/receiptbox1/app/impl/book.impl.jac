impl key_of(name: str) -> str {
    return " ".join(name.lower().split());
}

impl open_book(path: str = BOOK_FILE) -> Book {
    clear_graph();
    book = root ++> Book(path=path);
    if not os.path.exists(path) {
        return book;
    }
    try {
        with open(path, encoding="utf-8") as f {
            kept = decode[KeptBook](json.load(f));
        }
    } except (ValueError, CodecError) as e {
        raise Unreadable(f"{path} is not a Receiptbox file Receiptbox can read ({e})");
    }
    book.next_number = kept.next_number;
    for k in kept.receipts {
        place(k.number, k.read, k.photo, k.digest);
    }
    return book;
}

impl clear_graph {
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
    for b in [root --> [?:Book]] {
        del b;
    }
}

impl save_book(book: Book) {
    kept = KeptBook(next_number=book.next_number);
    for r in all_receipts() {
        kept.receipts.append(
            KeptReceipt(number=r.number, photo=r.photo, digest=r.digest, read=read_of(r))
        );
    }
    tmp = book.path + ".tmp";
    with open(tmp, "w", encoding="utf-8") as f {
        f.write(json.dumps(encode(kept), indent=2));
        f.write("\n");
    }
    os.replace(tmp, book.path);
}

impl shop_named(name: str) -> Shop {
    found = [root --> [?:Shop, key == key_of(name)]];
    if found {
        return found[0];
    }
    return root ++> Shop(name=name.strip(), key=key_of(name));
}

impl thing_named(name: str) -> Thing {
    found = [root --> [?:Thing, key == key_of(name)]];
    if found {
        return found[0];
    }
    return root ++> Thing(name=name.strip(), key=key_of(name));
}

impl place(number: int, read: ReceiptRead, photo: str, digest: str) -> Receipt {
    r = shop_named(read.shop) +>:Issued:+> Receipt(
        number=number, date=read.date, photo=photo, digest=digest
    );
    for l in read.lines {
        line = r +>:Holds:+> Line(
            quantity=l.quantity, unit_price=l.unit_price, amount=l.amount, category=l.category
        );
        line +>:Of:+> thing_named(l.thing);
    }
    return r;
}

impl add_receipt(book: Book, read: ReceiptRead, photo: str = "", digest: str = "") -> Receipt {
    r = place(book.next_number, read, photo, digest);
    book.next_number += 1;
    return r;
}

impl all_receipts -> list[Receipt] {
    out: list[Receipt] = [];
    for s in [root --> [?:Shop]] {
        out.extend([s ->:Issued:->]);
    }
    return sorted(out, key=lambda (r: Receipt) -> tuple[str, int] { (r.date, r.number) });
}

impl find_receipt(number: int) -> Receipt | None {
    for r in all_receipts() {
        if r.number == number {
            return r;
        }
    }
    return None;
}

impl receipt_with_digest(digest: str) -> Receipt | None {
    for r in all_receipts() {
        if r.digest == digest {
            return r;
        }
    }
    return None;
}

impl shop_of(r: Receipt) -> Shop {
    return [r <-:Issued:<-][0];
}

impl lines_of(r: Receipt) -> list[Line] {
    return [r ->:Holds:->];
}

impl thing_of(l: Line) -> Thing {
    return [l ->:Of:->][0];
}

impl receipt_of(l: Line) -> Receipt {
    return [l <-:Holds:<-][0];
}

impl total_of(r: Receipt) -> float {
    return round(sum([l.amount for l in lines_of(r)]), 2);
}

impl read_of(r: Receipt) -> ReceiptRead {
    return ReceiptRead(
        shop=shop_of(r).name,
        date=r.date,
        lines=[
            LineRead(
                thing=thing_of(l).name,
                quantity=l.quantity,
                unit_price=l.unit_price,
                amount=l.amount,
                category=l.category,
            )
            for l in lines_of(r)
        ],
    );
}

impl summary_of(r: Receipt) -> ReceiptSummary {
    return ReceiptSummary(
        number=r.number,
        date=r.date,
        shop=shop_of(r).name,
        things=len(lines_of(r)),
        total=total_of(r),
    );
}

impl delete_receipt(book: Book, number: int) -> ReceiptSummary {
    r = find_receipt(number);
    if r is None {
        raise NotFound(f"there is no receipt {number}");
    }
    gone = summary_of(r);
    shop = shop_of(r);
    things = [thing_of(l) for l in lines_of(r)];
    for l in lines_of(r) {
        del l;
    }
    del r;
    if not [shop ->:Issued:->] {
        del shop;
    }
    for t in things {
        if not [t <-:Of:<-] {
            del t;
        }
    }
    return gone;
}

impl shop_totals -> list[ShopTotal] {
    out: list[ShopTotal] = [];
    for s in [root --> [?:Shop]] {
        rs = [s ->:Issued:->];
        out.append(
            ShopTotal(name=s.name, receipts=len(rs), spent=round(sum([total_of(r) for r in rs]), 2))
        );
    }
    return sorted(out, key=lambda (t: ShopTotal) -> str { t.name.lower() });
}

impl receipt_summaries(month: str = "") -> list[ReceiptSummary] {
    return [summary_of(r) for r in all_receipts() if r.date.startswith(month)];
}

impl receipt_detail(number: int) -> ReceiptDetail | None {
    r = find_receipt(number);
    if r is None {
        return None;
    }
    return ReceiptDetail(
        receipt=summary_of(r),
        lines=[
            LineView(
                thing=thing_of(l).name,
                quantity=l.quantity,
                unit_price=l.unit_price,
                amount=l.amount,
                category=l.category.name.lower(),
            )
            for l in lines_of(r)
        ],
    );
}

impl spending(month: str = "", group: str = "") -> Spending {
    sums: dict[str, float] = {};
    total = 0.0;
    rs = [r for r in all_receipts() if r.date.startswith(month)];
    for r in rs {
        for l in lines_of(r) {
            total += l.amount;
            name = shop_of(r).name if group == "shop" else l.category.name.lower();
            if group {
                sums[name] = sums.get(name, 0.0) + l.amount;
            }
        }
    }
    parts = [SpendPart(name=k, amount=round(v, 2)) for (k, v) in sums.items()];
    return Spending(
        month=month,
        group=group,
        total=round(total, 2),
        receipts=len(rs),
        parts=sorted(parts, key=lambda (p: SpendPart) -> float { -p.amount }),
    );
}

impl thing_names -> list[str] {
    return sorted([t.name for t in [root --> [?:Thing]]], key=lambda (n: str) -> str { n.lower() });
}

impl where_bought(thing: str) -> list[ThingPrices] {
    k = key_of(thing);
    found = [root --> [?:Thing, key == k]];
    if not found {
        found = [t for t in [root --> [?:Thing]] if k in t.key];
    }
    out: list[ThingPrices] = [];
    for t in sorted(found, key=lambda (t: Thing) -> str { t.key }) {
        prices: dict[str, list[float]] = {};
        for l in [t <-:Of:<-] {
            shop = shop_of(receipt_of(l)).name;
            prices[shop] = prices.get(shop, []) + [l.unit_price];
        }
        shops = [
            ShopPrices(shop=s, lowest=min(ps), highest=max(ps), times=len(ps))
            for (s, ps) in prices.items()
        ];
        out.append(
            ThingPrices(
                thing=t.name, shops=sorted(shops, key=lambda (p: ShopPrices) -> float { p.lowest })
            ),
        );
    }
    return out;
}
