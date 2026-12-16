impl money(cents: int) -> float {
    return round(cents / 100, 2);
}

impl cents_of(amount: float) -> int {
    return int(round(amount * 100));
}

impl norm(name: str) -> str {
    return " ".join(name.lower().split());
}

impl category_of(word: str) -> Category {
    for c in Category {
        if c.name == word.strip().upper() {
            return c;
        }
    }
    return Category.OTHER;
}

impl shop_named(called: str) -> Shop | None {
    wanted = norm(called);
    for s in [root --> [?:Shop]] {
        if norm(s.name) == wanted {
            return s;
        }
    }
    return None;
}

impl item_named(called: str) -> Item | None {
    wanted = norm(called);
    for i in [root --> [?:Item]] {
        if norm(i.name) == wanted {
            return i;
        }
    }
    return None;
}

impl receipt_numbered(n: int) -> Receipt | None {
    found = [root --> [?:Receipt, num == n]];
    if found {
        return found[0];
    }
    return None;
}

impl receipt_with_digest(d: str) -> Receipt | None {
    if not d {
        return None;
    }
    found = [root --> [?:Receipt, digest == d]];
    if found {
        return found[0];
    }
    return None;
}

impl next_num -> int {
    nums = [r.num for r in [root --> [?:Receipt]]];
    return max(nums) + 1 if nums else 1;
}

impl add_receipt(
    shop: str, date: str, lines: list[Bought], photo: str = "", digest: str = "", num: int = 0
) -> Receipt {
    at = shop_named(shop);
    if at is None {
        at = root ++> Shop(name=" ".join(shop.split()));
    }
    r = root ++> Receipt(num=num if num > 0 else next_num(), date=date, photo=photo, digest=digest);
    r +>:AtShop:+> at;
    for b in lines {
        it = item_named(b.thing);
        if it is None {
            it = root ++> Item(name=" ".join(b.thing.split()), category=b.category);
        }
        r +>:Line(qty=b.qty, price=b.price, amount=b.amount):+> it;
    }
    return r;
}

impl shop_of(r: Receipt) -> Shop {
    return [r ->:AtShop:->][0];
}

impl total_cents(r: Receipt) -> int {
    return sum([e.amount for e in [edge r ->:Line:->]]);
}

impl in_month(r: Receipt, month: str) -> bool {
    return month == "" or r.date.startswith(month + "-");
}

impl all_receipts(month: str = "") -> list[Receipt] {
    kept = [r for r in [root --> [?:Receipt]] if in_month(r, month)];
    return sorted(kept, key=lambda (r: Receipt) -> tuple[str, int] { (r.date, r.num) });
}

impl receipt_rows(month: str = "") -> list[ReceiptRow] {
    return [
        ReceiptRow(
            receipt=r.num,
            date=r.date,
            shop=shop_of(r).name,
            lines=len([edge r ->:Line:->]),
            total=money(total_cents(r)),
        )
        for r in all_receipts(month)
    ];
}

impl lines_of(r: Receipt) -> list[LineRow] {
    rows: list[LineRow] = [];
    for e in [edge r ->:Line:->] {
        it: Item = [e -->][0];
        rows.append(
            LineRow(
                thing=it.name,
                category=it.category.name.lower(),
                qty=e.qty,
                price=money(e.price),
                amount=money(e.amount),
            ),
        );
    }
    return rows;
}

impl receipt_detail(n: int) -> ReceiptDetail | None {
    r = receipt_numbered(n);
    if r is None {
        return None;
    }
    return ReceiptDetail(
        receipt=r.num,
        date=r.date,
        shop=shop_of(r).name,
        total=money(total_cents(r)),
        lines=lines_of(r),
    );
}

impl shop_rows -> list[ShopRow] {
    rows: list[ShopRow] = [];
    for s in [root --> [?:Shop]] {
        visits = [s <-:AtShop:<-];
        rows.append(
            ShopRow(
                shop=s.name,
                receipts=len(visits),
                spent=money(sum([total_cents(r) for r in visits])),
            ),
        );
    }
    return sorted(rows, key=lambda (row: ShopRow) -> str { row.shop.lower() });
}

impl spending(month: str = "", grouped: str = "") -> Spending {
    kept = all_receipts(month);
    sums: dict[str, int] = {};
    total = 0;
    for r in kept {
        for e in [edge r ->:Line:->] {
            total += e.amount;
            name = shop_of(r).name;
            if grouped == "category" {
                it: Item = [e -->][0];
                name = it.category.name.lower();
            }
            sums[name] = sums.get(name, 0) + e.amount;
        }
    }
    groups: list[Group] = [];
    if grouped in ("shop", "category") {
        for (name, c) in sorted(sums.items(), key=lambda (kv: tuple[str, int]) -> int { -kv[1] }) {
            groups.append(Group(name=name, spent=money(c)));
        }
    }
    return Spending(month=month, receipts=len(kept), total=money(total), groups=groups);
}

impl things_like(called: str) -> list[Item] {
    exact = item_named(called);
    if exact is not None {
        return [exact];
    }
    wanted = norm(called);
    if not wanted {
        return [];
    }
    found = [i for i in [root --> [?:Item]] if wanted in norm(i.name)];
    return sorted(found, key=lambda (i: Item) -> str { i.name.lower() });
}

impl prices_of(it: Item) -> ThingPrices {
    low: dict[str, int] = {};
    high: dict[str, int] = {};
    times: dict[str, int] = {};
    for e in [edge it <-:Line:<-] {
        r: Receipt = [e <--][0];
        name = shop_of(r).name;
        unit = e.price;
        low[name] = min(low.get(name, unit), unit);
        high[name] = max(high.get(name, unit), unit);
        times[name] = times.get(name, 0) + 1;
    }
    shops = [
        ShopPrice(shop=name, lowest=money(low[name]), highest=money(high[name]), times=times[name])
        for name in low
    ];
    shops = sorted(shops, key=lambda (p: ShopPrice) -> float { p.lowest });
    return ThingPrices(thing=it.name, category=it.category.name.lower(), shops=shops);
}

impl where_bought(called: str) -> list[ThingPrices] {
    return [prices_of(it) for it in things_like(called)];
}

impl thing_rows -> list[ThingRow] {
    rows = [
        ThingRow(thing=i.name, category=i.category.name.lower(), times=len([i <-:Line:<-]))
        for i in [root --> [?:Item]]
    ];
    return sorted(rows, key=lambda (t: ThingRow) -> str { t.thing.lower() });
}

impl delete_receipt(n: int) -> Deleted | None {
    r = receipt_numbered(n);
    if r is None {
        return None;
    }
    at = shop_of(r);
    shop_name = at.name;
    bought = [r ->:Line:->];
    del r;
    shop_gone = len([at <-:AtShop:<-]) == 0;
    if shop_gone {
        del at;
    }
    gone: list[str] = [];
    for it in bought {
        if it.name not in gone and len([it <-:Line:<-]) == 0 {
            gone.append(it.name);
            del it;
        }
    }
    return Deleted(receipt=n, shop=shop_name, shop_gone=shop_gone, things_gone=gone);
}
