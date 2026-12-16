"""The receipts kept: shops, receipts, their lines and the things bought, and what was spent on them."""

import json;
import os;
import re;

enum Category {
    FOOD,
    HOUSEHOLD,
    DRINK,
    OTHER,
}

sem Category.FOOD = "Something to eat, and milk: bread, fruit, vegetables, meat, cheese, snacks.";
sem Category.HOUSEHOLD = "Something for the home: cleaning, paper, kitchen and bathroom goods.";
sem Category.DRINK = "Something to drink but milk: juice, soda, water, coffee, tea, beer, wine.";
sem Category.OTHER = "Anything that is none of the others.";

node Book {
    has next_number: int = 1;
}

node Shop {
    has name: str;
}

node Thing {
    has name: str,
        category: Category = Category.OTHER;
}

node Receipt {
    has number: int,
        date: str,
        photo: str = "",
        digest: str = "";
}

node Line {
    has qty: float,
        price: int,
        amount: int;
}

edge At: Receipt --> Shop {}

edge Holds: Receipt --> Line {}

edge Of: Line --> Thing {}

obj Bought {
    has thing: str,
        qty: float,
        price: int,
        amount: int,
        category: Category = Category.OTHER;
}

obj ShopRow {
    has name: str,
        receipts: int,
        spent: int;
}

obj ReceiptRow {
    has number: int,
        date: str,
        shop: str,
        items: int,
        total: int,
        photo: str;
}

obj LineRow {
    has receipt: int,
        date: str,
        shop: str,
        thing: str,
        category: str,
        qty: float,
        price: int,
        amount: int;
}

obj SumRow {
    has label: str,
        amount: int;
}

obj PriceRow {
    has thing: str,
        shop: str,
        lowest: int,
        highest: int,
        times: int;
}

obj ThingRow {
    has name: str,
        category: str,
        times: int;
}

obj NotFound(Exception) {}

obj BadFile(Exception) {}

glob DATA_FILE: str = "receiptbox.json";

def book_of -> Book;

def key_of(name: str) -> str;

def money(cents: int) -> str;

def cents_of(amount: float) -> int;

def month_ok(month: str) -> bool;

def find_shop(name: str) -> Shop | None;

def find_thing(name: str) -> Thing | None;

def find_receipt(wanted: int) -> Receipt;

def add_receipt(
    shop: str, date: str, lines: list[Bought], photo: str = "", digest: str = ""
) -> Receipt;

def receipt_with(wanted: str) -> Receipt | None;

def delete_receipt(number: int) -> list[str];

def shop_of(r: Receipt) -> Shop;

def total_of(r: Receipt) -> int;

def all_receipts -> list[Receipt];

def receipt_rows -> list[ReceiptRow];

def shop_rows -> list[ShopRow];

def thing_rows -> list[ThingRow];

def line_rows(
    month: str = "", shop: str = "", category: str = "", thing: str = ""
) -> list[LineRow];

def spent_rows(month: str = "", group: str = "") -> list[SumRow];

def matching_things(name: str) -> list[Thing];

def price_rows(name: str) -> list[PriceRow];

def data_path -> str;

def forget;

def load(path: str = "");

def save(path: str = "");
