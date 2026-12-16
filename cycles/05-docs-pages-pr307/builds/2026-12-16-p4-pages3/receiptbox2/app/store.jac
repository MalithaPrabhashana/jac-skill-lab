"""The receipts kept in the current folder: shops, receipts, their lines and the things bought, as a graph under root."""

import json;
import os;

glob DATA_FILE: str = "receiptbox.json",
     next_number: int = 1;

node Shop {
    has name: str,
        key: str;
}

node Thing {
    has name: str,
        key: str,
        category: str = "other";
}

node Receipt {
    has number: int,
        date: str,
        photo: str = "";
}

node Line {
    has qty: float,
        price: float;
}

edge At: Receipt --> Shop {}

edge Holds: Receipt --> Line {}

edge Of: Line --> Thing {}

obj ShopRow {
    has name: str,
        receipts: int,
        spent: float;
}

obj ReceiptRow {
    has number: int,
        shop: str,
        date: str,
        items: int,
        total: float;
}

obj LineRow {
    has thing: str,
        category: str,
        qty: float,
        price: float;
}

obj ThingRow {
    has name: str,
        category: str,
        times: int;
}

obj Share {
    has name: str,
        spent: float;
}

obj Spending {
    has month: str,
        group: str,
        total: float,
        shares: list[Share];
}

obj PricePaid {
    has shop: str,
        lowest: float,
        highest: float,
        times: int;
}

obj WhereBought {
    has thing: str,
        shops: list[PricePaid];
}

def load_box(path: str = DATA_FILE);
def save_box(path: str = DATA_FILE);
def add_receipt(reading: Reading, photo: str = "") -> Receipt;
def find_receipt(num: int) -> Receipt | None;
def receipt_total(r: Receipt) -> float;
def receipt_shop(r: Receipt) -> str;
def shops_list -> list[ShopRow];
def receipts_list(month: str = "") -> list[ReceiptRow];
def receipt_lines(num: int) -> list[LineRow] | None;
def spending(month: str = "", group: str = "") -> Spending;
def where_bought(called: str) -> list[WhereBought];
def delete_receipt(num: int) -> bool;
def things_list -> list[ThingRow];
def name_key(text: str) -> str;
def unit_price(l: Line) -> float;
def money(x: float) -> float;
