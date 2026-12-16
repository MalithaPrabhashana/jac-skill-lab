"""Where receipts are kept: shops, things, receipts and their lines in one SQLite file, and the questions asked of them."""

import sqlite3;
import pathlib;
import threading;
import from jaclang.comptime { reads }

glob SCHEMA: str = """
PRAGMA foreign_keys = ON;
CREATE TABLE IF NOT EXISTS shops (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL UNIQUE COLLATE NOCASE
);
CREATE TABLE IF NOT EXISTS things (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL UNIQUE COLLATE NOCASE,
    category TEXT NOT NULL
);
CREATE TABLE IF NOT EXISTS receipts (
    id INTEGER PRIMARY KEY,
    shop_id INTEGER NOT NULL REFERENCES shops(id),
    date TEXT NOT NULL,
    photo_hash TEXT NOT NULL DEFAULT ''
);
CREATE TABLE IF NOT EXISTS lines (
    id INTEGER PRIMARY KEY,
    receipt_id INTEGER NOT NULL REFERENCES receipts(id),
    thing_id INTEGER NOT NULL REFERENCES things(id),
    qty REAL NOT NULL,
    unit INTEGER NOT NULL,
    total INTEGER NOT NULL
);
""";

glob LINE_SELECT: str = """
SELECT r.id, r.date, s.name, t.name, t.category, l.qty, l.unit, l.total
FROM lines l
JOIN receipts r ON r.id = l.receipt_id
JOIN shops s ON s.id = r.shop_id
JOIN things t ON t.id = l.thing_id
""";

def cents(amount: float) -> int;

def money(amount: int) -> str;

obj Store {
    has db: sqlite3.Connection,
        lock: threading.Lock = threading.Lock();

    @reads
    def rows(sql: str, params: list[any]) -> list[any];

    def add(receipt: ReadReceipt, photo_hash: str = "") -> int;
    @reads
    def kept_photo(photo_hash: str) -> int;
    @reads
    def shops -> list[ShopRow];
    @reads
    def receipts -> list[ReceiptRow];
    @reads
    def receipt(receipt_id: int) -> ReceiptRow;
    @reads
    def lines(
        receipt_id: int = 0, month: str = "", shop: str = "", category: str = "", thing: str = ""
    ) -> list[LineRow];
    @reads
    def spent(month: str = "", group: str = "") -> list[Total];
    @reads
    def where(thing: str) -> list[ThingPrices];
    def delete(receipt_id: int) -> ReceiptRow;
    def close;
}

def open_store(path: str, readonly: bool = False) -> Store;
