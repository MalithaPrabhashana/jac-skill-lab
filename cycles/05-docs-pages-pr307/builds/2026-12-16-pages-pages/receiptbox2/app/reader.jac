"""Reading a receipt photo: the checks made before the model sees it, and the model's reading of shop, date and lines."""

import hashlib;
import os;
import from stdjac { By, ByError }

glob MOST_BYTES: int = 2 * 1024 * 1024;

glob STAND_IN: dyn By | None = None;

obj PhotoError(Exception) {}

obj Photo {
    has path: str,
        data: bytes,
        ctype: str,
        digest: str;
}

obj ReadLine {
    has thing: str,
        quantity: float,
        price: float,
        category: Category;
}

sem ReadLine.thing = "The thing bought, as the receipt names it, such as 'Milk 1L'.";
sem ReadLine.quantity = "How many were bought; 1 when the receipt does not say.";
sem ReadLine.price = "The price of one, in the receipt's currency, as a number. When the receipt "
    "shows only the line's total, that total divided by the quantity.";
sem ReadLine.category = "What kind of thing it is.";

obj ReadReceipt {
    has seen: str,
        is_receipt: bool,
        shop: str,
        date: str,
        lines: list[ReadLine];
}

sem ReadReceipt.seen = "First, in one sentence, what the photo really shows, and whether text is "
    "printed on it.";
sem ReadReceipt.is_receipt = "True only when the photo shows a printed shop receipt whose shop, "
    "date and lines can be read. False for any other picture: then the shop and date are empty and "
    "there are no lines.";
sem ReadReceipt.shop = "The shop's name, as printed at the top of the receipt.";
sem ReadReceipt.date = "The date of the purchase, as YYYY-MM-DD.";
sem ReadReceipt.lines = "Every line of the receipt that is a thing bought, in order; not the "
    "totals, tax, payment or change lines.";

def check_photo(path: str) -> Photo;
def read_with(answerer: dyn By | None);
def answerer -> dyn By;
def read_receipt(photo: File) -> ReadReceipt by answerer();

sem read_receipt = "Read a photo of a shop receipt: the shop, the date, and every thing bought "
    "with how many and the price of one, each with its category. Write only what is printed in the "
    "photo: never invent a shop, a date or a line. A photo that is not a receipt is answered with "
    "is_receipt false.";
sem read_receipt.photo = "The photo of the receipt.";

def scan(photo: Photo) -> NewReceipt;
