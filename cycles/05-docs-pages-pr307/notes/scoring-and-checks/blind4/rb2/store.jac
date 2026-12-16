"""The receipts kept: shops, receipts, their lines and the things bought, as a graph saved to a file.

The graph hangs off `root`: each `Shop` issues its `Receipt`s, each receipt holds its `Line`s, and each line
is of one `Item`, the thing bought. `load` builds it from the file and `save` writes it back.
"""

import json;
import os;

glob CATEGORIES: list[str] = ["food", "household", "drink", "other"],
     next_number: int = 1;

node Shop {
    has name: str;
}

node Item {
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
        unit_cents: int,
        total_cents: int;
}

edge Issued: Shop --> Receipt {}

edge Holds: Receipt --> Line {}

edge Of: Line --> Item {}

obj StoreError(Exception) {}

obj NewLine {
    has thing: str,
        quantity: float,
        unit_price: float,
        total: float,
        category: str = "other";
}

obj ReceiptRow {
    has number: int,
        date: str,
        shop: str,
        lines: int,
        total: float;
}

obj ShopRow {
    has name: str,
        receipts: int,
        spent: float;
}

obj SpendRow {
    has label: str,
        total: float;
}

obj PlaceRow {
    has shop: str,
        lowest: float,
        highest: float,
        times: int;
}

obj ThingPlaces {
    has thing: str,
        category: str,
        places: list[PlaceRow];
}

obj ThingRow {
    has name: str,
        category: str,
        times: int;
}

obj LineRow {
    has receipt: int,
        date: str,
        shop: str,
        thing: str,
        category: str,
        quantity: float,
        unit_price: float,
        total: float;
}

def same_name(a: str, b: str) -> bool;
def find_shop(called: str) -> Shop | None;
def find_item(called: str) -> Item | None;
def find_receipt(wanted: int) -> Receipt | None;
def shop_of(r: Receipt) -> Shop;
def item_of(l: Line) -> Item;
def receipt_total(r: Receipt) -> int;
def add_receipt(shop: str, date: str, lines: list[NewLine], photo: str = "") -> Receipt;
def delete_receipt(number: int) -> ReceiptRow | None;
def row_of(r: Receipt) -> ReceiptRow;
def all_receipts(month: str = "") -> list[ReceiptRow];
def all_shops -> list[ShopRow];
def spent(month: str = "", group: str = "") -> list[SpendRow];
def all_things -> list[ThingRow];
def matching_items(thing: str) -> list[Item];
def where(thing: str) -> list[ThingPlaces];
def lines_bought(
    month: str = "", shop: str = "", category: str = "", thing: str = "", receipt: int = 0
) -> list[LineRow];
def clear;
def load(path: str);
def save(path: str);
