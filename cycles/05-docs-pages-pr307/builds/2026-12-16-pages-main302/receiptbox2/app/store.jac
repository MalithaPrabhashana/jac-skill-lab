"""The receipt box: shops, receipts, their lines and the things bought, kept in a file and answered from as a graph."""

import json;
import os;
import re;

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
        photo: str = "";
}

node Line {
    has quantity: float,
        cents: int;
}

edge Issued: Shop --> Receipt {}

edge Holds: Receipt --> Line {}

edge Of: Line --> Thing {}

glob next_number: int = 1;

obj NotFound(Exception) {}

obj BadBox(Exception) {}

obj ShopRow {
    has name: str,
        receipts: int,
        spent: float;
}

sem ShopRow.receipts = "How many receipts are kept from the shop.";
sem ShopRow.spent = "Everything spent at the shop.";

obj ReceiptRow {
    has number: int,
        date: str,
        shop: str,
        lines: int,
        total: float;
}

sem ReceiptRow.number = "The receipt's number, which names it.";
sem ReceiptRow.date = "The date of the purchase, YYYY-MM-DD.";
sem ReceiptRow.lines = "How many lines the receipt has.";
sem ReceiptRow.total = "What the receipt came to.";

obj LineRow {
    has thing: str,
        category: str,
        quantity: float,
        price: float,
        amount: float;
}

sem LineRow.price = "The price of one.";
sem LineRow.amount = "The line's total: quantity times price.";

obj SpentRow {
    has name: str,
        spent: float;
}

obj Spending {
    has month: str,
        total: float,
        rows: list[SpentRow];
}

sem Spending.month = "The month counted, YYYY-MM, or empty for all time.";
sem Spending.total = "Everything spent in that time.";
sem Spending.rows = "The total split by shop or by category, largest first; empty when not split.";

obj PriceRow {
    has shop: str,
        lowest: float,
        highest: float,
        times: int;
}

sem PriceRow.lowest = "The lowest price paid for one at the shop.";
sem PriceRow.highest = "The highest price paid for one at the shop.";
sem PriceRow.times = "How many receipts from the shop have the thing.";

obj ThingPrices {
    has thing: str,
        category: str,
        shops: list[PriceRow];
}

sem ThingPrices.shops = "Every shop the thing was bought at, cheapest first.";

obj ThingRow {
    has name: str,
        category: str,
        times: int;
}

sem ThingRow.times = "How many receipts have the thing.";

def key_of(name: str) -> str;

def money(cents: int) -> float;

def all_shops -> list[Shop];

def all_things -> list[Thing];

def all_receipts -> list[Receipt];

def shop_of(r: Receipt) -> Shop;

def thing_of(l: Line) -> Thing;

def lines_of(r: Receipt) -> list[Line];

def receipts_with(t: Thing) -> list[Receipt];

def line_cents(l: Line) -> int;

def receipt_cents(r: Receipt) -> int;

def find_shop(name: str) -> Shop | None;

def find_thing(name: str) -> Thing | None;

def find_receipt(number: int) -> Receipt | None;

def shop_named(name: str) -> Shop;

def thing_named(name: str, category: str) -> Thing;

def keep_receipt(
    shop: str, date: str, lines: list[tuple[str, float, int, str]], photo: str = "", number: int = 0
) -> Receipt;

def add_read(read: ReadReceipt, photo: str = "") -> Receipt;

def delete_receipt(number: int) -> ReceiptRow;

def clear_box;

def load_box(path: str);

def save_box(path: str);

def shop_rows -> list[ShopRow];

def receipt_row(r: Receipt) -> ReceiptRow;

def receipt_rows(month: str = "") -> list[ReceiptRow];

def line_rows(number: int) -> list[LineRow];

def is_month(month: str) -> bool;

def spending(month: str = "", split: str = "") -> Spending;

def prices_of(thing: str) -> ThingPrices;

def thing_rows -> list[ThingRow];

def things_like(text: str) -> list[str];
