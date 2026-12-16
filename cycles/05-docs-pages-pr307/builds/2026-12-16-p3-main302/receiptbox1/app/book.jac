"""The kept receipts: shops, receipts, their lines and the things bought, as a graph saved in the current folder."""

import json;
import os;
import from stdjac { CodecError, decode, encode }

glob BOOK_FILE: str = "receiptbox.json";

obj NotFound(Exception) {}

obj Unreadable(Exception) {}

node Book {
    has path: str,
        next_number: int = 1;
}

node Shop {
    has name: str,
        key: str;
}

node Thing {
    has name: str,
        key: str;
}

node Receipt {
    has number: int,
        date: str,
        photo: str = "",
        digest: str = "";
}

node Line {
    has quantity: float,
        unit_price: float,
        amount: float,
        category: Category;
}

edge Issued: Shop --> Receipt {}

edge Holds: Receipt --> Line {}

edge Of: Line --> Thing {}

obj KeptReceipt {
    has number: int,
        photo: str = "",
        digest: str = "",
        read: ReceiptRead;
}

obj KeptBook {
    has version: int = 1,
        next_number: int = 1,
        receipts: list[KeptReceipt] = [];
}

obj ShopTotal {
    has name: str,
        receipts: int,
        spent: float;
}

obj ReceiptSummary {
    has number: int,
        date: str,
        shop: str,
        things: int,
        total: float;
}

obj LineView {
    has thing: str,
        quantity: float,
        unit_price: float,
        amount: float,
        category: str;
}

obj ReceiptDetail {
    has receipt: ReceiptSummary,
        lines: list[LineView];
}

obj SpendPart {
    has name: str,
        amount: float;
}

obj Spending {
    has month: str,
        group: str,
        total: float,
        receipts: int,
        parts: list[SpendPart];
}

obj ShopPrices {
    has shop: str,
        lowest: float,
        highest: float,
        times: int;
}

obj ThingPrices {
    has thing: str,
        shops: list[ShopPrices];
}

def key_of(name: str) -> str;

def open_book(path: str = BOOK_FILE) -> Book;

def clear_graph;

def save_book(book: Book);

def shop_named(name: str) -> Shop;

def thing_named(name: str) -> Thing;

def place(number: int, read: ReceiptRead, photo: str, digest: str) -> Receipt;

def add_receipt(book: Book, read: ReceiptRead, photo: str = "", digest: str = "") -> Receipt;

def all_receipts -> list[Receipt];

def find_receipt(number: int) -> Receipt | None;

def receipt_with_digest(digest: str) -> Receipt | None;

def shop_of(r: Receipt) -> Shop;

def lines_of(r: Receipt) -> list[Line];

def thing_of(l: Line) -> Thing;

def receipt_of(l: Line) -> Receipt;

def total_of(r: Receipt) -> float;

def read_of(r: Receipt) -> ReceiptRead;

def summary_of(r: Receipt) -> ReceiptSummary;

def delete_receipt(book: Book, number: int) -> ReceiptSummary;

def shop_totals -> list[ShopTotal];

def receipt_summaries(month: str = "") -> list[ReceiptSummary];

def receipt_detail(number: int) -> ReceiptDetail | None;

def spending(month: str = "", group: str = "") -> Spending;

def thing_names -> list[str];

def where_bought(thing: str) -> list[ThingPrices];
