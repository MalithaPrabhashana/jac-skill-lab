"""What was spent: totals by month, shop and category, where a thing was bought, and the text each answer prints as."""

import re;

obj ShopTotal {
    has name: str,
        receipts: int,
        spent: int;
}

obj Share {
    has label: str,
        spent: int;
}

obj Spent {
    has month: str,
        per: str,
        total: int,
        receipts: int,
        parts: list[Share] = [];
}

obj PricePaid {
    has shop: str,
        lowest: int,
        highest: int,
        times: int;
}

obj ThingPrices {
    has thing: str,
        category: str,
        shops: list[PricePaid] = [];
}

def money(amount: int) -> str;
def check_month(month: str) -> str;
def in_month(r: Receipt, month: str) -> bool;
def shop_totals -> list[ShopTotal];
def spent(month: str = "", per: str = "") -> Spent;
def where(thing: str) -> list[ThingPrices];
def shops_text -> str;
def receipts_text(month: str = "", with_lines: bool = False) -> str;
def receipt_text(number: int) -> str;
def spent_text(month: str = "", per: str = "") -> str;
def where_text(thing: str) -> str;
def things_text(category: str = "") -> str;
def table(rows: list[list[str]], right: list[int]) -> str;
