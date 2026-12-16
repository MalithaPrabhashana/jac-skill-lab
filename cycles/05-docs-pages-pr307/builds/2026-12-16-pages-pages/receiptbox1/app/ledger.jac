"""The kept receipts: shops, things bought, receipts and their lines, a graph saved to a file in the folder.

A receipt leads to the shop it was bought at and to its lines; each line leads to the thing it bought.
A shop or a thing no receipt leads to is taken out with the last receipt that mentioned it.
"""

import json;
import os;
import re;
import from datetime { date }

enum Category {
    FOOD,
    HOUSEHOLD,
    DRINK,
    OTHER,
}

sem Category = "What kind of thing was bought.";
sem Category.FOOD = "Something to eat: groceries, bread, fruit, vegetables, meat, dairy such as "
    "milk, cheese, snacks.";
sem Category.HOUSEHOLD = "For the home: cleaning things, soap, detergent, paper towels, kitchen "
    "supplies.";
sem Category.DRINK = "Something to drink, apart from milk: juice, water, soda, coffee, tea, beer, "
    "wine.";
sem Category.OTHER = "Anything that is none of the others.";

obj LineIn {
    has thing: str,
        quantity: float,
        unit_price: float,
        price: float,
        category: Category;
}

sem LineIn = "One line of a receipt: one thing bought.";
sem LineIn.thing = "The thing bought, as the receipt names it, in ordinary capitals (Milk 1L, not "
    "MILK 1L).";
sem LineIn.quantity = "How many were bought: the count, or the weight for something sold by "
    "weight. 1 when the receipt shows none.";
sem LineIn.unit_price = "The price of one, as a plain number in the receipt's currency.";
sem LineIn.price = "What the whole line cost, as a plain number: the amount printed at the end of "
    "the line.";
sem LineIn.category = "The kind of thing it is.";

obj ReceiptIn {
    has shop: str,
        date: str,
        lines: list[LineIn];
}

sem ReceiptIn = "A shop receipt.";
sem ReceiptIn.shop = "The shop's name, in ordinary capitals (Greenleaf Market, not GREENLEAF "
    "MARKET).";
sem ReceiptIn.date = "The date of the receipt, as YYYY-MM-DD.";
sem ReceiptIn.lines = "Every thing bought, in the receipt's order. Totals, tax and payment lines "
    "are not things bought.";

node Shop {
    has name: str,
        key: str;
}

node Thing {
    has name: str,
        key: str,
        category: Category;
}

node Receipt {
    has number: int,
        date: str,
        photo: str = "";
}

node Line {
    has quantity: float,
        unit: int,
        price: int;
}

edge BoughtAt: Receipt --> Shop {}

edge Holds: Receipt --> Line {}

edge Of: Line --> Thing {}

obj NotFound(Exception) {}

obj BadData(Exception) {}

obj Removed {
    has number: int,
        shops: list[str] = [],
        things: list[str] = [];
}

glob next_number: int = 1;

def key_of(name: str) -> str;
def cents(amount: float) -> int;
def check_date(text: str) -> str;
def shop_named(name: str) -> Shop | None;
def thing_named(name: str) -> Thing | None;
def add_receipt(r: ReceiptIn, photo: str = "") -> Receipt;
def same_receipt(r: ReceiptIn) -> Receipt | None;
def all_receipts -> list[Receipt];
def all_shops -> list[Shop];
def all_things -> list[Thing];
def find_receipt(wanted: int) -> Receipt;
def shop_of(r: Receipt) -> Shop;
def lines_of(r: Receipt) -> list[Line];
def thing_of(l: Line) -> Thing;
def receipts_at(s: Shop) -> list[Receipt];
def lines_of_thing(t: Thing) -> list[Line];
def receipt_of(l: Line) -> Receipt;
def total_of(r: Receipt) -> int;
def delete_receipt(number: int) -> Removed;
def keep(number: int, r: ReceiptIn, photo: str) -> Receipt;
def forget;
def load(path: str);
def save(path: str);
