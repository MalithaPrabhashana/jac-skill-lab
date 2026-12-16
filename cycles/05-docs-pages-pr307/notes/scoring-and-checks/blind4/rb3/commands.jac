"""The plain commands: each turns what the graph holds into the lines Receiptbox prints, or refuses a wrong name."""

import os;

def amount_text(x: float) -> str;

def qty_text(q: float) -> str;

def receipt_num(given: str) -> int;

def show_shops -> list[str];

def show_receipts(month: str = "") -> list[str];

def show_spent(month: str = "", grouped: str = "") -> list[str];

def show_where(thing: str) -> list[str];

def show_receipt(n: int) -> list[str];

def do_delete(n: int) -> list[str];

def add_photo(p: Photo) -> list[str];
