impl Book.postinit {
    self.db = sqlite3.connect(self.path);
    self.db.executescript(
        "PRAGMA foreign_keys = ON;"
        "CREATE TABLE IF NOT EXISTS shops ("
        " id INTEGER PRIMARY KEY, name TEXT NOT NULL UNIQUE COLLATE NOCASE);"
        "CREATE TABLE IF NOT EXISTS things ("
        " id INTEGER PRIMARY KEY, name TEXT NOT NULL UNIQUE COLLATE NOCASE,"
        " category TEXT NOT NULL);"
        "CREATE TABLE IF NOT EXISTS receipts ("
        " id INTEGER PRIMARY KEY, shop_id INTEGER NOT NULL REFERENCES shops(id),"
        " date TEXT NOT NULL, photo TEXT NOT NULL DEFAULT '', digest TEXT NOT NULL DEFAULT '');"
        "CREATE TABLE IF NOT EXISTS lines ("
        " id INTEGER PRIMARY KEY, receipt_id INTEGER NOT NULL REFERENCES receipts(id),"
        " thing_id INTEGER NOT NULL REFERENCES things(id),"
        " quantity REAL NOT NULL, price INTEGER NOT NULL);"
        "CREATE TABLE IF NOT EXISTS settings (key TEXT PRIMARY KEY, value TEXT NOT NULL);",
    );
    if self.readonly {
        self.db.execute("PRAGMA query_only = ON");
    }
}

impl Book.close {
    self.db.close();
}

impl Book.shop_id(name: str) -> int {
    row = self.db.execute("SELECT id FROM shops WHERE name = ?", (name,)).fetchone();
    if row is not None {
        return int(row[0]);
    }
    return int(self.db.execute("INSERT INTO shops (name) VALUES (?)", (name,)).lastrowid);
}

impl Book.thing_id(name: str, category: Category) -> int {
    row = self.db.execute("SELECT id FROM things WHERE name = ?", (name,)).fetchone();
    if row is not None {
        return int(row[0]);
    }
    return int(
        self.db.execute(
            "INSERT INTO things (name, category) VALUES (?, ?)", (name, category.value)
        ).lastrowid,
    );
}

impl Book.add(receipt: NewReceipt) -> int {
    shop = tidy(receipt.shop);
    if shop == "" {
        raise BookError("a receipt needs a shop");
    }
    if not valid_date(receipt.date) {
        raise BookError(f"'{receipt.date}' is not a date (YYYY-MM-DD)");
    }
    if len(receipt.lines) == 0 {
        raise BookError("a receipt needs at least one line");
    }
    for line in receipt.lines {
        if tidy(line.thing) == "" {
            raise BookError("every line needs the thing bought");
        }
        if line.quantity <= 0 or line.price < 0 {
            raise BookError(
                f"'{line.thing}': the quantity must be above 0 and the price not below 0"
            );
        }
    }
    with self.db {
        shop_id = self.shop_id(shop);
        id = int(
            self.db.execute(
                "INSERT INTO receipts (shop_id, date, photo, digest) VALUES (?, ?, ?, ?)",
                (shop_id, receipt.date, receipt.photo, receipt.digest),
            ).lastrowid,
        );
        for line in receipt.lines {
            thing_id = self.thing_id(tidy(line.thing), line.category);
            self.db.execute(
                "INSERT INTO lines (receipt_id, thing_id, quantity, price) VALUES (?, ?, ?, ?)",
                (id, thing_id, line.quantity, cents(line.price)),
            );
        }
    }
    return id;
}

impl Book.find_photo(digest: str) -> int {
    if digest == "" {
        return 0;
    }
    row = self.db.execute("SELECT id FROM receipts WHERE digest = ?", (digest,)).fetchone();
    return 0 if row is None else int(row[0]);
}

impl Book.find_same(receipt: NewReceipt) -> int {
    wanted = sorted([
        (tidy(l.thing).lower(), float(l.quantity), cents(l.price))
        for l in receipt.lines
    ]);
    candidates = self.db.execute(
        "SELECT r.id FROM receipts r JOIN shops s ON s.id = r.shop_id"
        " WHERE s.name = ? AND r.date = ? ORDER BY r.id",
        (tidy(receipt.shop), receipt.date),
    ).fetchall();
    for c in candidates {
        rows = self.db.execute(
            "SELECT lower(t.name), l.quantity, l.price FROM lines l JOIN things t ON t.id = "
            "l.thing_id"
            " WHERE l.receipt_id = ?",
            (c[0],),
        ).fetchall();
        kept = sorted([(str(r[0]), float(r[1]), int(r[2])) for r in rows]);
        if kept == wanted {
            return int(c[0]);
        }
    }
    return 0;
}

impl Book.shops -> list[ShopRow] {
    rows = self.db.execute(
        "SELECT s.name, COUNT(DISTINCT r.id),"
        " COALESCE(SUM(CAST(ROUND(l.quantity * l.price) AS INTEGER)), 0)"
        " FROM shops s JOIN receipts r ON r.shop_id = s.id"
        " LEFT JOIN lines l ON l.receipt_id = r.id"
        " GROUP BY s.id ORDER BY s.name COLLATE NOCASE",
    ).fetchall();
    return [ShopRow(shop=str(r[0]), receipts=int(r[1]), spent=money(int(r[2]))) for r in rows];
}

impl Book.things -> list[str] {
    rows = self.db.execute("SELECT name FROM things ORDER BY name COLLATE NOCASE").fetchall();
    return [str(r[0]) for r in rows];
}

impl Book.receipts(month: str = "") -> list[ReceiptRow] {
    rows = self.db.execute(
        "SELECT r.id, r.date, s.name, COUNT(l.id),"
        " COALESCE(SUM(CAST(ROUND(l.quantity * l.price) AS INTEGER)), 0)"
        " FROM receipts r JOIN shops s ON s.id = r.shop_id"
        " LEFT JOIN lines l ON l.receipt_id = r.id"
        " WHERE substr(r.date, 1, 7) = ? OR ? = ''"
        " GROUP BY r.id ORDER BY r.date, r.id",
        (month, month),
    ).fetchall();
    return [
        ReceiptRow(
            receipt=int(r[0]),
            date=str(r[1]),
            shop=str(r[2]),
            lines=int(r[3]),
            total=money(int(r[4])),
        )
        for r in rows
    ];
}

impl Book.receipt(id: int) -> ReceiptRow {
    for r in self.receipts() {
        if r.receipt == id {
            return r;
        }
    }
    raise BookError(f"there is no receipt {id}: `receiptbox receipts` lists them");
}

impl Book.lines(id: int) -> list[LineRow] {
    self.receipt(id);
    rows = self.db.execute(
        "SELECT t.name, t.category, l.quantity, l.price,"
        " CAST(ROUND(l.quantity * l.price) AS INTEGER)"
        " FROM lines l JOIN things t ON t.id = l.thing_id"
        " WHERE l.receipt_id = ? ORDER BY l.id",
        (id,),
    ).fetchall();
    return [
        LineRow(
            thing=str(r[0]),
            category=str(r[1]),
            quantity=float(r[2]),
            price=money(int(r[3])),
            total=money(int(r[4])),
        )
        for r in rows
    ];
}

impl Book.spent(month: str = "", per: str = "") -> Spending {
    if month != "" and not valid_month(month) {
        raise BookError(f"'{month}' is not a month (YYYY-MM)");
    }
    group = {"": "''", "shop": "s.name", "category": "t.category"};
    if per not in group {
        raise BookError(f"spending is shown by shop or by category, not by '{per}'");
    }
    rows = self.db.execute(
        f"SELECT {group[per]}, SUM(CAST(ROUND(l.quantity * l.price) AS INTEGER))"
        " FROM lines l JOIN receipts r ON r.id = l.receipt_id"
        " JOIN shops s ON s.id = r.shop_id JOIN things t ON t.id = l.thing_id"
        " WHERE substr(r.date, 1, 7) = ? OR ? = ''"
        f" GROUP BY {group[per]} ORDER BY 2 DESC, 1",
        (month, month),
    ).fetchall();
    parts = [Part(name=str(r[0]), spent=money(int(r[1]))) for r in rows];
    total = sum([int(r[1]) for r in rows]);
    return Spending(month=month, per=per, total=money(total), parts=parts if per != "" else []);
}

impl Book.where(thing: str) -> list[Bought] {
    wanted = tidy(thing);
    if wanted == "" {
        raise BookError("say which thing to look for");
    }
    found = self.db.execute(
        "SELECT id, name, category FROM things WHERE name = ?", (wanted,)
    ).fetchall();
    if len(found) == 0 {
        found = self.db.execute(
            "SELECT id, name, category FROM things WHERE instr(lower(name), lower(?)) > 0"
            " ORDER BY name COLLATE NOCASE",
            (wanted,),
        ).fetchall();
    }
    if len(found) == 0 {
        raise BookError(
            f"no receipt has '{wanted}' on it: `receiptbox receipts` lists what is kept"
        );
    }
    out: list[Bought] = [];
    for t in found {
        rows = self.db.execute(
            "SELECT s.name, MIN(l.price), MAX(l.price), COUNT(*)"
            " FROM lines l JOIN receipts r ON r.id = l.receipt_id JOIN shops s ON s.id = r.shop_id"
            " WHERE l.thing_id = ? GROUP BY s.id ORDER BY 2, s.name COLLATE NOCASE",
            (t[0],),
        ).fetchall();
        out.append(
            Bought(
                thing=str(t[1]),
                category=str(t[2]),
                places=[
                    Place(
                        shop=str(r[0]),
                        lowest=money(int(r[1])),
                        highest=money(int(r[2])),
                        times=int(r[3]),
                    )
                    for r in rows
                ],
            ),
        );
    }
    return out;
}

impl Book.purchases(
    thing: str = "", category: str = "", shop: str = "", month: str = ""
) -> list[Purchase] {
    if month != "" and not valid_month(month) {
        raise BookError(f"'{month}' is not a month (YYYY-MM)");
    }
    rows = self.db.execute(
        "SELECT r.id, r.date, s.name, t.name, t.category, l.quantity, l.price,"
        " CAST(ROUND(l.quantity * l.price) AS INTEGER)"
        " FROM lines l JOIN receipts r ON r.id = l.receipt_id"
        " JOIN shops s ON s.id = r.shop_id JOIN things t ON t.id = l.thing_id"
        " WHERE instr(lower(t.name), lower(?)) > 0 AND (t.category = lower(?) OR ? = '')"
        " AND instr(lower(s.name), lower(?)) > 0 AND (substr(r.date, 1, 7) = ? OR ? = '')"
        " ORDER BY r.date, r.id, l.id",
        (tidy(thing), category, category, tidy(shop), month, month),
    ).fetchall();
    return [
        Purchase(
            receipt=int(r[0]),
            date=str(r[1]),
            shop=str(r[2]),
            thing=str(r[3]),
            category=str(r[4]),
            quantity=float(r[5]),
            price=money(int(r[6])),
            total=money(int(r[7])),
        )
        for r in rows
    ];
}

impl Book.delete(id: int) -> Deleted {
    self.receipt(id);
    shop_row = self.db.execute("SELECT shop_id FROM receipts WHERE id = ?", (id,)).fetchone();
    shop_id = int(shop_row[0]);
    thing_ids = [
        int(r[0])
        for r in self.db.execute(
            "SELECT DISTINCT thing_id FROM lines WHERE receipt_id = ?", (id,)
        ).fetchall()
    ];
    shops: list[str] = [];
    things: list[str] = [];
    with self.db {
        self.db.execute("DELETE FROM lines WHERE receipt_id = ?", (id,));
        self.db.execute("DELETE FROM receipts WHERE id = ?", (id,));
        left = self.db.execute(
            "SELECT COUNT(*) FROM receipts WHERE shop_id = ?", (shop_id,)
        ).fetchone();
        if int(left[0]) == 0 {
            name = self.db.execute("SELECT name FROM shops WHERE id = ?", (shop_id,)).fetchone();
            shops.append(str(name[0]));
            self.db.execute("DELETE FROM shops WHERE id = ?", (shop_id,));
        }
        for thing_id in thing_ids {
            used = self.db.execute(
                "SELECT COUNT(*) FROM lines WHERE thing_id = ?", (thing_id,)
            ).fetchone();
            if int(used[0]) == 0 {
                name = self.db.execute(
                    "SELECT name FROM things WHERE id = ?", (thing_id,)
                ).fetchone();
                things.append(str(name[0]));
                self.db.execute("DELETE FROM things WHERE id = ?", (thing_id,));
            }
        }
    }
    return Deleted(receipt=id, shops=shops, things=sorted(things));
}

impl Book.setting(key: str) -> str {
    row = self.db.execute("SELECT value FROM settings WHERE key = ?", (key,)).fetchone();
    return "" if row is None else str(row[0]);
}

impl Book.set_setting(key: str, value: str) {
    with self.db {
        if value == "" {
            self.db.execute("DELETE FROM settings WHERE key = ?", (key,));
        } else {
            self.db.execute(
                "INSERT INTO settings (key, value) VALUES (?, ?)"
                " ON CONFLICT(key) DO UPDATE SET value = excluded.value",
                (key, value),
            );
        }
    }
}

impl cents(amount: float) -> int {
    return int(round(amount * 100));
}

impl money(cents_: int) -> float {
    return round(cents_ / 100, 2);
}

impl tidy(text: str) -> str {
    return " ".join(text.split());
}

impl valid_month(month: str) -> bool {
    return re.fullmatch(r"\d{4}-(0[1-9]|1[0-2])", month) is not None;
}

impl valid_date(date: str) -> bool {
    if re.fullmatch(r"\d{4}-\d{2}-\d{2}", date) is None {
        return False;
    }
    try {
        datetime.date.fromisoformat(date);
    } except ValueError {
        return False;
    }
    return True;
}
