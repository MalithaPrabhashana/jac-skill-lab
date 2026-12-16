"""The receipts kept: shops, receipts and the things bought on them, held as a graph and kept in a JSON file."""

import json;
import os;
import from jaclang.comptime { reads }

glob CATEGORIES: list[str] = ["food", "household", "drink", "other"];

node Shop {
    has name: str;
}

node Thing {
    has name: str,
        category: str = "other";
}

node Receipt {
    has number: int,
        date: str,
        photo: str = "",
        digest: str = "";
}

edge At: Receipt --> Shop {}

edge Bought: Receipt --> Thing {
    has qty: float = 1.0,
        each: float = 0.0,
        total: float = 0.0;
}

obj Line {
    has thing: str,
        qty: float = 1.0,
        each: float = 0.0,
        total: float = 0.0,
        category: str = "other";
}

obj ReceiptRow {
    has number: int,
        shop: str,
        date: str,
        photo: str,
        lines: list[Line],
        total: float;
}

obj ShopRow {
    has name: str,
        receipts: int,
        spent: float,
        last: str;
}

obj Spend {
    has key: str,
        total: float,
        receipts: int;
}

obj Price {
    has thing: str,
        shop: str,
        lowest: float,
        highest: float,
        times: int,
        last: str;
}

obj Book {
    has path: str = "receiptbox.json",
        next: int = 1;

    def load;
    def save;
    def add(shop: str, date: str, lines: list[Line], photo: str = "", digest: str = "") -> int;
    @reads
    def find(number: int) -> Receipt | None;
    @reads
    def with_digest(digest: str) -> Receipt | None;
    @reads
    def receipt(number: int) -> ReceiptRow | None;
    @reads
    def receipts(month: str = "", shop: str = "") -> list[ReceiptRow];
    @reads
    def shops -> list[ShopRow];
    @reads
    def things(category: str = "") -> list[Line];
    @reads
    def spent(month: str = "", by_what: str = "") -> list[Spend];
    @reads
    def where(thing: str) -> list[Price];
    def delete(number: int) -> bool;
}

@reads
def key_of(name: str) -> str;
def shop_named(name: str) -> Shop;
def thing_named(name: str, category: str) -> Thing;
@reads
def row_of(r: Receipt) -> ReceiptRow;
@reads
def shop_of(r: Receipt) -> str;
@reads
def cents(x: float) -> float;
@reads
def valid_month(month: str) -> bool;
@reads
def valid_date(date: str) -> bool;
