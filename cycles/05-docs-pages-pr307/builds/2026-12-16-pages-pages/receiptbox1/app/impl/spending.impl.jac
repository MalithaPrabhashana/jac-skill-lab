impl money(amount: int) -> str {
    sign = "-" if amount < 0 else "";
    return f"{sign}{abs(amount) // 100}.{abs(amount) % 100:02d}";
}

impl check_month(month: str) -> str {
    m = month.strip();
    if not re.fullmatch(r"\d{4}-(0[1-9]|1[0-2])", m) {
        raise ValueError(f"'{month}' is not a month as YYYY-MM, such as 2026-05");
    }
    return m;
}

impl in_month(r: Receipt, month: str) -> bool {
    return not month or r.date.startswith(month + "-");
}

impl shop_totals -> list[ShopTotal] {
    totals: list[ShopTotal] = [];
    for s in all_shops() {
        kept = receipts_at(s);
        totals.append(
            ShopTotal(name=s.name, receipts=len(kept), spent=sum([total_of(r) for r in kept]))
        );
    }
    return sorted(totals, key=lambda (t: ShopTotal) -> int { -t.spent });
}

impl spent(month: str = "", per: str = "") -> Spent {
    m = check_month(month) if month else "";
    if per not in ["", "shop", "category"] {
        raise ValueError(f"spending is split by shop or by category, not by '{per}'");
    }
    kept = [r for r in all_receipts() if in_month(r, m)];
    sums: dict[str, int] = {};
    total = 0;
    for r in kept {
        for l in lines_of(r) {
            total += l.price;
            if per == "shop" {
                label = shop_of(r).name;
            } elif per == "category" {
                label = thing_of(l).category.name.lower();
            } else {
                continue;
            }
            sums[label] = sums.get(label, 0) + l.price;
        }
    }
    parts = sorted(
        [Share(label=k, spent=v) for (k, v) in sums.items()],
        key=lambda (s: Share) -> tuple[int, str] { (-s.spent, s.label) },
    );
    return Spent(month=m, per=per, total=total, receipts=len(kept), parts=parts);
}

impl where(thing: str) -> list[ThingPrices] {
    wanted = key_of(thing);
    if not wanted {
        raise NotFound("name a thing to look for");
    }
    exact = thing_named(thing);
    things: list[Thing] = [];
    if exact is not None {
        things = [exact];
    } else {
        words = wanted.split();
        things = [t for t in all_things() if all([w in t.key for w in words])];
    }
    if not things {
        raise NotFound(f"nothing called '{thing}' was bought");
    }
    found: list[ThingPrices] = [];
    for t in things {
        units: dict[str, list[int]] = {};
        for l in lines_of_thing(t) {
            shop = shop_of(receipt_of(l)).name;
            units[shop] = units.get(shop, []) + [l.unit];
        }
        paid = [
            PricePaid(shop=shop, lowest=min(prices), highest=max(prices), times=len(prices))
            for (shop, prices) in units.items()
        ];
        found.append(
            ThingPrices(
                thing=t.name,
                category=t.category.name.lower(),
                shops=sorted(
                    paid, key=lambda (p: PricePaid) -> tuple[int, str] { (p.lowest, p.shop) }
                ),
            ),
        );
    }
    return found;
}

impl table(rows: list[list[str]], right: list[int]) -> str {
    widths = [max([len(row[i]) for row in rows]) for i in range(len(rows[0]))];
    out = [
        "  ".join([
            cell.rjust(widths[i]) if i in right else cell.ljust(widths[i])
            for (i, cell) in enumerate(row)
        ]).rstrip()
        for row in rows
    ];
    return "\n".join(out);
}

impl shops_text -> str {
    totals = shop_totals();
    if not totals {
        return "No receipts are kept yet: add one with `receiptbox add PHOTO`.";
    }
    rows = [["Shop", "Receipts", "Spent"]];
    for t in totals {
        rows.append([t.name, str(t.receipts), money(t.spent)]);
    }
    return table(rows, [1, 2]);
}

impl receipts_text(month: str = "", with_lines: bool = False) -> str {
    m = check_month(month) if month else "";
    kept = [r for r in all_receipts() if in_month(r, m)];
    if not kept {
        return f"No receipts are kept for {m}."
            if m
            else "No receipts are kept yet: add one with `receiptbox add PHOTO`.";
    }
    if with_lines {
        return "\n\n".join([receipt_text(r.number) for r in kept]);
    }
    rows = [["Receipt", "Date", "Shop", "Lines", "Total"]];
    for r in kept {
        rows.append([
            str(r.number),
            r.date,
            shop_of(r).name,
            str(len(lines_of(r))),
            money(total_of(r)),
        ]);
    }
    return table(rows, [0, 3, 4]);
}

impl receipt_text(number: int) -> str {
    r = find_receipt(number);
    head = f"Receipt {r.number}: {shop_of(r).name}, {r.date}";
    rows = [["Thing", "Category", "Quantity", "Each", "Price"]];
    for l in lines_of(r) {
        t = thing_of(l);
        q = str(int(l.quantity)) if l.quantity == int(l.quantity) else str(l.quantity);
        rows.append([t.name, t.category.name.lower(), q, money(l.unit), money(l.price)]);
    }
    rows.append(["Total", "", "", "", money(total_of(r))]);
    body = "\n".join(["  " + line for line in table(rows, [2, 3, 4]).split("\n")]);
    return head + "\n" + body;
}

impl spent_text(month: str = "", per: str = "") -> str {
    s = spent(month, per);
    when = f"in {s.month}" if s.month else "in all";
    if s.receipts == 0 {
        return f"Nothing was spent {when}: no receipts are kept for it.";
    }
    count = "1 receipt" if s.receipts == 1 else f"{s.receipts} receipts";
    head = f"Spent {when}: {money(s.total)} on {count}";
    if not s.per {
        return head;
    }
    rows = [[s.per.capitalize(), "Spent", "Share"]];
    for p in s.parts {
        share = round(100 * p.spent / s.total) if s.total else 0;
        rows.append([p.label, money(p.spent), f"{share}%"]);
    }
    rows.append(["Total", money(s.total), ""]);
    return head + "\n\n" + table(rows, [1, 2]);
}

impl where_text(thing: str) -> str {
    blocks: list[str] = [];
    for found in where(thing) {
        rows = [["Shop", "Bought", "Lowest", "Highest"]];
        for p in found.shops {
            times = "once" if p.times == 1 else f"{p.times} times";
            rows.append([p.shop, times, money(p.lowest), money(p.highest)]);
        }
        body = "\n".join(["  " + line for line in table(rows, [2, 3]).split("\n")]);
        blocks.append(f"{found.thing} ({found.category}), price of one:\n{body}");
    }
    return "\n\n".join(blocks);
}

impl things_text(category: str = "") -> str {
    wanted = category.strip().lower();
    names = [c.name.lower() for c in Category];
    if wanted and wanted not in names {
        raise ValueError(f"'{category}' is no category: they are {', '.join(names)}");
    }
    rows = [["Thing", "Category", "Bought", "Spent"]];
    for t in all_things() {
        c = t.category.name.lower();
        if wanted and c != wanted {
            continue;
        }
        lines = lines_of_thing(t);
        rows.append([t.name, c, str(len(lines)), money(sum([l.price for l in lines]))]);
    }
    if len(rows) == 1 {
        return f"No {wanted} things were bought." if wanted else "Nothing was bought yet.";
    }
    return table(rows, [2, 3]);
}
