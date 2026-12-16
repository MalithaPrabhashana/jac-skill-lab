"""The receipt book: shops, things bought, receipts and their lines, kept in SQLite.

Prices are kept in cents. A shop or a thing lives as long as one receipt mentions it.
"""

import datetime;
import re;
import sqlite3;

enum Category {
    FOOD = "food",
    HOUSEHOLD = "household",
    DRINK = "drink",
    OTHER = "other",
}

sem Category.FOOD = "Something to eat: bread, fruit, milk, meat, snacks.";
sem Category.HOUSEHOLD = "Something for the home: cleaning, paper, soap, laundry, tools.";
sem Category.DRINK = "Something to drink but milk: juice, soda, coffee, tea, water, beer, wine.";
sem Category.OTHER = "Anything else.";

obj BookError(Exception) {}

obj NewLine {
    has thing: str,
        quantity: float,
        price: float,
        category: Category = Category.OTHER;
}

obj NewReceipt {
    has shop: str,
        date: str,
        lines: list[NewLine],
        photo: str = "",
        digest: str = "";
}

obj ShopRow {
    has shop: str,
        receipts: int,
        spent: float;
}

obj ReceiptRow {
    has receipt: int,
        date: str,
        shop: str,
        lines: int,
        total: float;
}

obj LineRow {
    has thing: str,
        category: str,
        quantity: float,
        price: float,
        total: float;
}

obj Part {
    has name: str,
        spent: float;
}

obj Spending {
    has month: str,
        per: str,
        total: float,
        parts: list[Part];
}

obj Place {
    has shop: str,
        lowest: float,
        highest: float,
        times: int;
}

obj Bought {
    has thing: str,
        category: str,
        places: list[Place];
}

obj Purchase {
    has receipt: int,
        date: str,
        shop: str,
        thing: str,
        category: str,
        quantity: float,
        price: float,
        total: float;
}

obj Deleted {
    has receipt: int,
        shops: list[str],
        things: list[str];
}

obj Book {
    has path: str = "receiptbox.db",
        readonly: bool = False,
        db: sqlite3.Connection postinit;

    def postinit;
    def close;
    def add(receipt: NewReceipt) -> int;
    def find_photo(digest: str) -> int;
    def find_same(receipt: NewReceipt) -> int;
    def shops -> list[ShopRow];
    def things -> list[str];
    def receipts(month: str = "") -> list[ReceiptRow];
    def receipt(id: int) -> ReceiptRow;
    def lines(id: int) -> list[LineRow];
    def spent(month: str = "", per: str = "") -> Spending;
    def where(thing: str) -> list[Bought];
    def purchases(
        thing: str = "", category: str = "", shop: str = "", month: str = ""
    ) -> list[Purchase];
    def delete(id: int) -> Deleted;
    def setting(key: str) -> str;
    def set_setting(key: str, value: str);
    def shop_id(name: str) -> int;
    def thing_id(name: str, category: Category) -> int;
}

def cents(amount: float) -> int;
def money(cents_: int) -> float;
def tidy(text: str) -> str;
def valid_month(month: str) -> bool;
def valid_date(date: str) -> bool;
