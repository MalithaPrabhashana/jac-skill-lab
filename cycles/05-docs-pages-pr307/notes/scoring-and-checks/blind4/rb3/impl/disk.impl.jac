impl data_path -> str {
    return os.path.join(os.getcwd(), DATA_FILE);
}

impl load(path: str) {
    if not os.path.exists(path) {
        return;
    }
    try {
        with open(path, encoding="utf-8") as f {
            kept = json.load(f);
        }
        for r in kept["receipts"] {
            lines = [
                Bought(
                    thing=str(l["thing"]),
                    category=category_of(str(l["category"])),
                    qty=float(l["qty"]),
                    price=int(l["price"]),
                    amount=int(l["amount"]),
                )
                for l in r["lines"]
            ];
            add_receipt(
                str(r["shop"]),
                str(r["date"]),
                lines,
                photo=str(r.get("photo", "")),
                digest=str(r.get("digest", "")),
                num=int(r["num"]),
            );
        }
    } except (ValueError, KeyError, TypeError) as e {
        raise Refused(
            f"{path} is not a file Receiptbox can read ({e}); move it aside to start again"
        );
    }
}

impl receipt_record(r: Receipt) -> dict[str, any] {
    lines: list[dict[str, any]] = [];
    for e in [edge r ->:Line:->] {
        it: Item = [e -->][0];
        lines.append({
            "thing": it.name,
            "category": it.category.name.lower(),
            "qty": e.qty,
            "price": e.price,
            "amount": e.amount,
        });
    }
    return {
        "num": r.num,
        "shop": shop_of(r).name,
        "date": r.date,
        "photo": r.photo,
        "digest": r.digest,
        "lines": lines,
    };
}

impl save(path: str) {
    kept = {"version": 1, "receipts": [receipt_record(r) for r in all_receipts()]};
    part = path + ".part";
    with open(part, "w", encoding="utf-8") as f {
        json.dump(kept, f, indent=2);
        f.write("\n");
    }
    os.replace(part, path);
}
