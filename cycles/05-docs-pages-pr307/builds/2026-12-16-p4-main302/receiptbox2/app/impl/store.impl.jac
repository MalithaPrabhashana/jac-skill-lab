impl cents(amount: float) -> int {
    return int(round(amount * 100));
}

impl money(amount: int) -> str {
    sign = "-" if amount < 0 else "";
    a = abs(amount);
    return f"{sign}{a // 100}.{a % 100:02d}";
}

impl open_store(path: str, readonly: bool = False) -> Store {
    db = sqlite3.connect(path);
    db.executescript(SCHEMA);
    db.execute("PRAGMA foreign_keys = ON");
    if not readonly {
        return Store(db=db);
    }
    db.close();
    uri = pathlib.Path(path).resolve().as_uri() + "?mode=ro";
    return Store(db=sqlite3.connect(uri, uri=True, check_same_thread=False));
}

impl Store.rows(sql: str, params: list[any]) -> list[any] {
    with self.lock {
        return self.db.execute(sql, params).fetchall();
    }
}

impl Store.add(receipt: ReadReceipt, photo_hash: str = "") -> int {
    with self.db {
        shop = receipt.shop.strip();
        self.db.execute("INSERT OR IGNORE INTO shops (name) VALUES (?)", (shop,));
        shop_id: int = self.db.execute(
            "SELECT id FROM shops WHERE name = ?", (shop,)
        ).fetchone()[0];
        cur = self.db.execute(
            "INSERT INTO receipts (shop_id, date, photo_hash) VALUES (?, ?, ?)",
            (shop_id, receipt.date.strip(), photo_hash),
        );
        receipt_id: int = cur.lastrowid;
        for line in receipt.lines {
            name = line.thing.strip();
            self.db.execute(
                "INSERT OR IGNORE INTO things (name, category) VALUES (?, ?)",
                (name, line.category.name.lower()),
            );
            thing_id: int = self.db.execute(
                "SELECT id FROM things WHERE name = ?", (name,)
            ).fetchone()[0];
            self.db.execute(
                "INSERT INTO lines (receipt_id, thing_id, qty, unit, total) VALUES (?, ?, ?, ?, ?)",
                (receipt_id, thing_id, line.qty, cents(line.unit_price), cents(line.total)),
            );
        }
    }
    return receipt_id;
}

impl Store.kept_photo(photo_hash: str) -> int {
    found = self.rows(
        "SELECT id FROM receipts WHERE photo_hash = ? AND photo_hash != ''", [photo_hash]
    );
    return int(found[0][0]) if found else 0;
}

impl Store.shops -> list[ShopRow] {
    rows = self.rows("""
        SELECT s.name,
               (SELECT COUNT(*) FROM receipts r WHERE r.shop_id = s.id),
               (SELECT COALESCE(SUM(l.total), 0) FROM lines l JOIN receipts r ON r.id = l.receipt_id
                WHERE r.shop_id = s.id)
        FROM shops s ORDER BY s.name COLLATE NOCASE
        """, []);
    return [ShopRow(name=str(r[0]), receipts=int(r[1]), spent=int(r[2])) for r in rows];
}

impl Store.receipts -> list[ReceiptRow] {
    rows = self.rows("""
        SELECT r.id, s.name, r.date,
               (SELECT COUNT(*) FROM lines l WHERE l.receipt_id = r.id),
               (SELECT COALESCE(SUM(l.total), 0) FROM lines l WHERE l.receipt_id = r.id)
        FROM receipts r JOIN shops s ON s.id = r.shop_id
        ORDER BY r.date, r.id
        """, []);
    return [
        ReceiptRow(id=int(r[0]), shop=str(r[1]), date=str(r[2]), lines=int(r[3]), total=int(r[4]))
        for r in rows
    ];
}

impl Store.receipt(receipt_id: int) -> ReceiptRow {
    for r in self.receipts() {
        if r.id == receipt_id {
            return r;
        }
    }
    raise NotFound(f"there is no receipt {receipt_id}");
}

impl Store.lines(
    receipt_id: int = 0, month: str = "", shop: str = "", category: str = "", thing: str = ""
) -> list[LineRow] {
    conds: list[str] = [];
    params: list[any] = [];
    if receipt_id != 0 {
        conds.append("r.id = ?");
        params.append(receipt_id);
    }
    if month != "" {
        conds.append("substr(r.date, 1, 7) = ?");
        params.append(month);
    }
    if shop != "" {
        conds.append("s.name LIKE ?");
        params.append(f"%{shop}%");
    }
    if category != "" {
        conds.append("t.category = ?");
        params.append(category.lower());
    }
    if thing != "" {
        conds.append("t.name LIKE ?");
        params.append(f"%{thing}%");
    }
    sql = LINE_SELECT;
    if conds {
        sql += " WHERE " + " AND ".join(conds);
    }
    sql += " ORDER BY r.date, r.id, l.id";
    rows = self.rows(sql, params);
    return [
        LineRow(
            receipt=int(r[0]),
            date=str(r[1]),
            shop=str(r[2]),
            thing=str(r[3]),
            category=str(r[4]),
            qty=float(r[5]),
            unit=int(r[6]),
            total=int(r[7]),
        )
        for r in rows
    ];
}

impl Store.spent(month: str = "", group: str = "") -> list[Total] {
    key = "'all'";
    if group == "shop" {
        key = "s.name";
    } elif group == "category" {
        key = "t.category";
    } elif group != "" {
        raise ValueError(f"cannot group by {group}");
    }
    sql = (
        f"SELECT {key}, COALESCE(SUM(l.total), 0) FROM lines l "
        + "JOIN receipts r ON r.id = l.receipt_id "
        + "JOIN shops s ON s.id = r.shop_id "
        + "JOIN things t ON t.id = l.thing_id"
    );
    params: list[any] = [];
    if month != "" {
        sql += " WHERE substr(r.date, 1, 7) = ?";
        params.append(month);
    }
    if group == "" {
        rows = self.rows(sql, params);
        return [Total(key="all", spent=int(rows[0][1]))];
    }
    sql += f" GROUP BY {key} ORDER BY SUM(l.total) DESC, {key}";
    rows = self.rows(sql, params);
    return [Total(key=str(r[0]), spent=int(r[1])) for r in rows];
}

impl Store.where(thing: str) -> list[ThingPrices] {
    wanted = thing.strip();
    found = self.rows("SELECT id, name FROM things WHERE name = ?", [wanted]);
    if not found {
        found = self.rows(
            "SELECT id, name FROM things WHERE name LIKE ? ORDER BY name COLLATE NOCASE",
            [f"%{wanted}%"],
        );
    }
    if not found {
        raise NotFound(f"nothing called '{wanted}' was bought");
    }
    out: list[ThingPrices] = [];
    for t in found {
        rows = self.rows("""
            SELECT s.name, MIN(l.unit), MAX(l.unit), COUNT(*)
            FROM lines l JOIN receipts r ON r.id = l.receipt_id JOIN shops s ON s.id = r.shop_id
            WHERE l.thing_id = ?
            GROUP BY s.id ORDER BY MIN(l.unit), s.name COLLATE NOCASE
            """, [t[0]]);
        out.append(
            ThingPrices(
                thing=str(t[1]),
                shops=[
                    PriceAt(shop=str(r[0]), lowest=int(r[1]), highest=int(r[2]), bought=int(r[3]))
                    for r in rows
                ],
            ),
        );
    }
    return out;
}

impl Store.delete(receipt_id: int) -> ReceiptRow {
    gone = self.receipt(receipt_id);
    with self.db {
        shop_id: int = self.db.execute(
            "SELECT shop_id FROM receipts WHERE id = ?", (receipt_id,)
        ).fetchone()[0];
        thing_ids = [
            int(r[0])
            for r in self.db.execute(
                "SELECT DISTINCT thing_id FROM lines WHERE receipt_id = ?", (receipt_id,)
            ).fetchall()
        ];
        self.db.execute("DELETE FROM lines WHERE receipt_id = ?", (receipt_id,));
        self.db.execute("DELETE FROM receipts WHERE id = ?", (receipt_id,));
        self.db.execute(
            "DELETE FROM shops WHERE id = ? AND NOT EXISTS (SELECT 1 FROM receipts WHERE shop_id = "
            "?)",
            (shop_id, shop_id),
        );
        for tid in thing_ids {
            self.db.execute(
                "DELETE FROM things WHERE id = ? AND NOT EXISTS (SELECT 1 FROM lines WHERE "
                "thing_id = ?)",
                (tid, tid),
            );
        }
    }
    return gone;
}

impl Store.close {
    self.db.close();
}
