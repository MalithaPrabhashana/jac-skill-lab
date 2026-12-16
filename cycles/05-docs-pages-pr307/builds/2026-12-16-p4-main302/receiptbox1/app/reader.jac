"""Reading receipt photos with the model: the checks a photo passes first, the model's reply, and why a model failed."""

import hashlib;
import os;
import re;
import from stdjac { By, ByError, CodecError }

obj ReadLine {
    has thing: str,
        qty: float,
        price: float,
        amount: float,
        category: Category;
}

sem ReadLine = "One line of the receipt: one thing bought.";
sem ReadLine.thing = "The thing bought, as the receipt names it, with any size or weight printed "
    "with it, such as 'Milk 1L'.";
sem ReadLine.qty = "How many were bought: the count, or the weight for something sold by weight. 1 "
    "when the receipt shows none.";
sem ReadLine.price = "The price of one, as printed. When only the line's total is printed, that "
    "total divided by qty.";
sem ReadLine.amount = "What the line cost in all, as printed at its end: qty times price.";
sem ReadLine.category = "What kind of thing it is.";

obj ReadReceipt {
    has shop: str,
        date: str,
        lines: list[ReadLine],
        total: float = 0.0;
}

sem ReadReceipt.shop = "The shop's name, as printed at the top of the receipt.";
sem ReadReceipt.date = "The date of the purchase, written YYYY-MM-DD. Empty when no date can be "
    "read.";
sem ReadReceipt.total = "The total printed on the receipt; 0 when none is printed.";
sem ReadReceipt.lines = "Every thing bought, in the order printed. Not the total, the tax, the "
    "change or a payment line. Empty when the picture is not a shop receipt.";

obj Photo {
    has path: str,
        name: str,
        image: File,
        digest: str;
}

obj BadPhoto(Exception) {}

obj ModelUnusable(Exception) {}

glob MOST_BYTES: int = 2 * 1024 * 1024;

glob READER: dyn By = llm(max_output_retries=2);

def read_photo(photo: File) -> ReadReceipt by READER;

sem read_photo = "Read a photo of a shop receipt: the shop, the date and every line, each with a "
    "category.";
sem read_photo.photo = "The photo of the receipt.";

def use_reader(answerer: dyn By);

def photo_of(path: str) -> Photo;

def why(e: Exception) -> str;

def read_receipt(photo: Photo) -> ReadReceipt;

def bought_of(receipt: ReadReceipt) -> list[Bought];

def clean_date(date: str) -> str;
