impl amount_text(x: float) -> str {
    return f"{x:.2f}";
}

impl qty_text(q: float) -> str {
    if q == int(q) {
        return str(int(q));
    }
    return f"{q:g}";
}

impl receipt_num(given: str) -> int {
    text = given.strip().lstrip("#");
    if not text.isdigit() {
        raise Refused(f"'{given}' is not a receipt number: `receiptbox receipts` lists them");
    }
    return int(text);
}

impl show_shops -> list[str] {
    rows = shop_rows();
    if not rows {
        return ["No shops yet: `receiptbox add PHOTO` reads a receipt."];
    }
    width = max([len(r.shop) for r in rows]);
    out: list[str] = [];
    for r in rows {
        visits = "receipt" if r.receipts == 1 else "receipts";
        out.append(
            f"{r.shop.ljust(width)}  {r.receipts:>3} {visits.ljust(8)}  {amount_text(r.spent):>9}"
        );
    }
    return out;
}

impl show_receipts(month: str = "") -> list[str] {
    rows = receipt_rows(month);
    if not rows {
        if month {
            return [f"No receipts in {month}."];
        }
        return ["No receipts yet: `receiptbox add PHOTO` reads one."];
    }
    width = max([len(r.shop) for r in rows]);
    out: list[str] = [];
    for r in rows {
        things = "line" if r.lines == 1 else "lines";
        out.append(
            f"#{r.receipt:<4} {(r.date or '?').ljust(10)}  {r.shop.ljust(width)}  {r.lines:>3} "
            f"{things.ljust(5)}  {amount_text(r.total):>9}",
        );
    }
    return out;
}

impl show_spent(month: str = "", grouped: str = "") -> list[str] {
    s = spending(month, grouped);
    when = f" in {month}" if month else "";
    if s.receipts == 0 {
        return [f"Nothing spent{when}: no receipts."];
    }
    count = "receipt" if s.receipts == 1 else "receipts";
    out: list[str] = [];
    if s.groups {
        width = max([len(g.name) for g in s.groups] + [5]);
        for g in s.groups {
            out.append(f"{g.name.ljust(width)}  {amount_text(g.spent):>9}");
        }
        out.append(f"{'total'.ljust(width)}  {amount_text(s.total):>9}  ({s.receipts} {count})");
        return out;
    }
    return [f"Spent {amount_text(s.total)}{when}, on {s.receipts} {count}."];
}

impl show_where(thing: str) -> list[str] {
    found = where_bought(thing);
    if not found {
        raise Refused(
            f"nothing called '{thing}' was bought: `receiptbox where` takes a thing from a receipt"
        );
    }
    out: list[str] = [];
    for t in found {
        out.append(f"{t.thing} ({t.category})");
        width = max([len(p.shop) for p in t.shops]);
        for p in t.shops {
            times = "once" if p.times == 1 else f"{p.times} times";
            if p.lowest == p.highest {
                out.append(f"  {p.shop.ljust(width)}  {amount_text(p.lowest)}  ({times})");
            } else {
                out.append(
                    f"  {p.shop.ljust(width)}  lowest {amount_text(p.lowest)}, highest "
                    f"{amount_text(p.highest)}  ({times})",
                );
            }
        }
    }
    return out;
}

impl show_receipt(n: int) -> list[str] {
    d = receipt_detail(n);
    if d is None {
        raise Refused(f"there is no receipt #{n}: `receiptbox receipts` lists them");
    }
    out = [f"#{d.receipt}  {d.date or '?'}  {d.shop}"];
    width = max([len(l.thing) for l in d.lines] + [5]);
    for l in d.lines {
        out.append(
            f"  {l.thing.ljust(width)}  {qty_text(l.qty):>4} x {amount_text(l.price):>7}  "
            f"{amount_text(l.amount):>8}  {l.category}",
        );
    }
    out.append(f"  {'total'.ljust(width)}  {' ' * 14}  {amount_text(d.total):>8}");
    return out;
}

impl do_delete(n: int) -> list[str] {
    gone = delete_receipt(n);
    if gone is None {
        raise Refused(f"there is no receipt #{n}: `receiptbox receipts` lists them");
    }
    out = [f"Deleted receipt #{gone.receipt} from {gone.shop}."];
    if gone.shop_gone {
        out.append(f"{gone.shop} is gone too: no other receipt is from it.");
    }
    if gone.things_gone {
        out.append(f"Gone with it, as no other receipt has them: {', '.join(gone.things_gone)}.");
    }
    return out;
}

impl add_photo(p: Photo) -> list[str] {
    kept = receipt_with_digest(p.digest);
    if kept is not None {
        return [f"{p.path} is kept already, as receipt #{kept.num}."];
    }
    got = read_receipt(p);
    r = add_receipt(
        got.shop, got.date, to_bought(got), photo=os.path.basename(p.path), digest=p.digest
    );
    return [f"Kept as receipt #{r.num}:"] + show_receipt(r.num);
}
