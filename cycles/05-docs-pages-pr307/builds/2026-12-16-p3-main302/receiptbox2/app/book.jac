"""The receipts Receiptbox keeps, with their shops, lines and things, in a file of the current folder between runs."""

import json;
import os;
import re;

glob BOOK_FILE: str = "receiptbox.json",
     next_number: int = 1;

node Shop {
    has name: str;
}

node Thing {
    has name: str,
        category: Category;
}

node Receipt {
    has number: int,
        date: str,
        photo: str = "",
        digest: str = "";
}

node Line {
    has quantity: float,
        unit_cents: int,
        cents: int;
}

edge At: Receipt --> Shop {}

edge Holds: Receipt --> Line {}

edge Of: Line --> Thing {}

obj BookError(Exception) {}

obj ShopRow {
    has name: str,
        receipts: int,
        spent: float;
}

sem ShopRow.spent = "What was spent there in all.";

obj ReceiptRow {
    has number: int,
        date: str,
        shop: str,
        lines: int,
        total: float;
}

sem ReceiptRow.number = "The receipt's number, which names it.";
sem ReceiptRow.date = "YYYY-MM-DD, or empty when the receipt showed none.";

obj LineRow {
    has thing: str,
        category: str,
        quantity: float,
        unit_price: float,
        amount: float;
}

obj Group {
    has label: str,
        spent: float;
}

obj Spent {
    has total: float,
        receipts: int,
        groups: list[Group] = [];
}

sem Spent.total = "What was spent in all.";
sem Spent.receipts = "How many receipts that was.";
sem Spent.groups = "The total split by shop or by category, largest first, when that was asked for.";

obj PricePaid {
    has shop: str,
        lowest: float,
        highest: float,
        times: int;
}

sem PricePaid.lowest = "The lowest price paid for one there.";
sem PricePaid.highest = "The highest price paid for one there.";
sem PricePaid.times = "How many receipts from that shop have it.";

obj ThingPrices {
    has thing: str,
        category: str,
        shops: list[PricePaid];
}

obj ThingRow {
    has name: str,
        category: str,
        bought: int,
        spent: float;
}

sem ThingRow.bought = "How many receipt lines have it.";

def same_name(a: str, b: str) -> bool;

def cents_of(amount: float) -> int;

def checked_date(text: str) -> str;

def find_shop(name: str) -> Shop | None;

def find_thing(name: str) -> Thing | None;

def find_receipt(wanted: int) -> Receipt | None;

def shop_of(r: Receipt) -> Shop;

def receipt_total(r: Receipt) -> int;

def receipts_in(month: str) -> list[Receipt];

def add_receipt(
    shop: str, date: str, lines: list[LineRow], photo: str = "", digest: str = ""
) -> Receipt;

def keep_draft(draft: Draft, photo: str = "", digest: str = "") -> Receipt;

def receipt_with_digest(photo_digest: str) -> int;

def drop_receipt(number: int) -> bool;

def row_of(r: Receipt) -> ReceiptRow;

def receipt_rows(month: str = "") -> list[ReceiptRow];

def receipt_lines(number: int) -> list[LineRow];

def shop_rows -> list[ShopRow];

def spending(month: str = "", grouping: str = "") -> Spent;

def matching_things(name: str) -> list[Thing];

def prices_of(name: str) -> list[ThingPrices];

def thing_rows(category: str = "") -> list[ThingRow];

def book_data -> dict[str, any];

def save_book(path: str = BOOK_FILE);

def open_book(path: str = BOOK_FILE);
