"""Reading receipt photos: the checks a photo must pass before it is sent, and the model that reads it into lines."""

import hashlib;
import os;
import re;
import from stdjac { By, ByError, CodecError }

glob MOST_BYTES: int = 2 * 1024 * 1024;

obj ReadLine {
    has thing: str,
        category: Category,
        quantity: float,
        unit_price: float,
        line_total: float;
}

sem ReadLine = "One line of the receipt: one thing bought.";
sem ReadLine.thing = "The thing bought, as the receipt names it, with its size if the receipt "
    "gives one (\"Milk 1L\").";
sem ReadLine.category = "What kind of thing it is.";
sem ReadLine.quantity = "How many were bought, or the weight for a thing sold by weight; 1 when "
    "the receipt does not say.";
sem ReadLine.unit_price = "The price of one, in the receipt's currency, as a plain number.";
sem ReadLine.line_total = "What the line cost in all, as the receipt prints it, as a plain number.";

obj ReadReceipt {
    has is_receipt: bool,
        shop: str,
        date: str,
        lines: list[ReadLine];
}

sem ReadReceipt.is_receipt = "False when the picture is not a shop receipt at all.";
sem ReadReceipt.shop = "The shop's name, as the top of the receipt gives it, written in ordinary "
    "capitals (Greenleaf Market, not GREENLEAF MARKET).";
sem ReadReceipt.date = "The date of the purchase, written YYYY-MM-DD; empty when the receipt shows "
    "none.";
sem ReadReceipt.lines = "Every thing bought, in the order printed. Leave out totals, subtotals, "
    "tax, change and payment lines.";

def read_photo(photo: File) -> ReadReceipt by reader;

sem read_photo = "Read the photo of a shop receipt: the shop, the date, and every line bought, "
    "each with a category.";
sem read_photo.photo = "The photo of the receipt.";

glob reader: dyn By = llm(max_output_retries=2);

obj Photo {
    has path: str,
        data: bytes,
        ctype: str,
        digest: str;
}

def kind_of(data: bytes) -> str;

def check_photo(path: str) -> Photo;

def plain_date(text: str) -> str;

def to_bought(got: ReadReceipt) -> list[Bought];

def read_receipt(p: Photo) -> ReadReceipt;
