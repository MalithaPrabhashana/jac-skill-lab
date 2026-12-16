"""Reading a receipt photo: the checks made before anything is sent, and what the model is asked to read."""

import hashlib;
import os;
import from stdjac { By }

glob MAX_BYTES: int = 2 * 1024 * 1024;

glob reader: dyn By = llm(max_output_retries=2);

enum Category {
    FOOD,
    HOUSEHOLD,
    DRINK,
    OTHER,
}

sem Category.FOOD = "Something to eat: groceries, fruit, bread, meat, snacks.";
sem Category.HOUSEHOLD = "Something for the home: cleaning, paper goods, toiletries, kitchen "
    "things.";
sem Category.DRINK = "Something to drink: milk, juice, water, soft drinks, coffee, tea, beer, wine.";
sem Category.OTHER = "Anything else: deposits, bags, magazines, services.";

obj ReadLine {
    has thing: str,
        qty: float,
        each: float,
        total: float,
        category: Category;
}

sem ReadLine.thing = "The thing bought, as the receipt names it, in normal capitalisation (Milk "
    "1L, not MILK 1L).";
sem ReadLine.qty = "How many were bought, or the weight for things sold by weight. 1 when the "
    "receipt does not say.";
sem ReadLine.each = "The price of one, as a number without a currency sign.";
sem ReadLine.total = "What the line cost in all, as a number without a currency sign.";
sem ReadLine.category = "The kind of thing bought.";

obj Reading {
    has is_receipt: bool,
        shop: str,
        date: str,
        lines: list[ReadLine],
        total: float;
}

sem Reading.is_receipt = "True when the picture is a shop receipt that can be read; false for "
    "anything else.";
sem Reading.shop = "The shop's name as printed at the top, in normal capitalisation (Greenleaf "
    "Market).";
sem Reading.date = "The date of the purchase as YYYY-MM-DD, or an empty string when none is "
    "printed.";
sem Reading.lines = "Every line of things bought, in the order printed. Not the total, tax or "
    "payment lines.";
sem Reading.total = "The receipt's printed total, or 0 when none is printed.";

obj Photo {
    has path: str,
        data: bytes,
        ctype: str,
        digest: str;
}

obj PhotoError(Exception) {
    has text: str;
}

def check_photo(path: str) -> Photo;

def read_receipt(photo: File) -> Reading by reader;

sem read_receipt = "Read a photo of a shop receipt: the shop, the date, and each line of things "
    "bought with how many, the price of one, the line's total, and its category.";
sem read_receipt.photo = "The photo of the receipt.";

def read_photo(p: Photo) -> Reading;
