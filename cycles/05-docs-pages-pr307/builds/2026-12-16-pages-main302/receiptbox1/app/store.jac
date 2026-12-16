"""What receiptbox keeps: shops, their receipts and the things bought, and the file in the current folder they live in."""

import json;
import os;

enum Category {
    FOOD,
    HOUSEHOLD,
    DRINK,
    OTHER,
}

obj Bought {
    has thing: str,
        qty: float,
        unit_price: float,
        amount: float,
        category: Category;
}

obj ReadReceipt {
    has shop: str,
        date: str,
        lines: list[Bought];
}

sem Category.FOOD = "Something to eat: bread, milk, fruit, meat, snacks.";
sem Category.HOUSEHOLD = "For the home: cleaning, paper towels, soap, laundry, batteries.";
sem Category.DRINK = "Something to drink other than milk: juice, cola, water, coffee, tea, beer.";
sem Category.OTHER = "Anything else.";
sem Bought.thing = "The thing bought, as printed on its line (Milk 1L, Paper towels), in normal "
    "case.";
sem Bought.qty = "How many were bought: the number before the x, else 1.";
sem Bought.unit_price = "The price of one, as printed.";
sem Bought.amount = "What the line cost in all, the number at the end of the line.";
sem Bought.category = "What kind of thing it is.";
sem ReadReceipt.shop = "The shop's name, written as a person would write it (Corner Store 24, not "
    "CORNER STORE 24).";
sem ReadReceipt.date = "The date printed on the receipt, as YYYY-MM-DD.";
sem ReadReceipt.lines = "Every line of things bought, in order; not the total, tax or payment "
    "lines.";

node Shop {
    has name: str;
}

node Receipt {
    has number: int,
        date: str,
        photo: str = "";
}

node Thing {
    has name: str,
        category: str = "other";
}

edge Issued: Shop --> Receipt {}

edge Line: Receipt --> Thing {
    has qty: float = 1.0,
        unit: int = 0,
        amount: int = 0;
}

obj LineRow {
    has thing: str,
        category: str,
        qty: float,
        unit: int,
        amount: int;
}

obj ReceiptRow {
    has number: int,
        shop: str,
        date: str,
        photo: str,
        lines: list[LineRow],
        cents: int;
}

obj ShopRow {
    has name: str,
        receipts: int,
        cents: int;
}

obj Total {
    has key: str,
        cents: int;
}

obj PriceRow {
    has thing: str,
        shop: str,
        lowest: int,
        highest: int,
        times: int;
}

obj NotFound(Exception) {}

obj BadData(Exception) {}

glob DATA_FILE: str = "receiptbox.json",
     next_number: int = 1;

def key_of(name: str) -> str;

def cents(x: float) -> int;

def money(c: int) -> str;

def find_shop(called: str) -> Shop | None;

def find_thing(called: str) -> Thing | None;

def shop_of(r: Receipt) -> Shop;

def all_receipts -> list[Receipt];

def find_receipt(number: int) -> Receipt;

def in_month(r: Receipt, month: str) -> bool;

def add_receipt(read: ReadReceipt, photo: str = "") -> Receipt;

def receipt_row(r: Receipt) -> ReceiptRow;

def receipts(month: str = "") -> list[ReceiptRow];

def shops -> list[ShopRow];

def spent(month: str = "", group: str = "") -> list[Total];

def matching_things(called: str) -> list[Thing];

def where(called: str) -> list[PriceRow];

def delete_receipt(number: int) -> ReceiptRow;

def load(path: str = DATA_FILE);

def save(path: str = DATA_FILE);
