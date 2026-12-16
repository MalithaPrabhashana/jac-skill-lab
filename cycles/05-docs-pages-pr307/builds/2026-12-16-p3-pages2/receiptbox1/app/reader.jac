"""Reading a receipt photo with a model: the checks a photo passes first, and what the model reads from it."""

import os;
import from datetime { date }
import from stdjac { By, ByError }

glob MOST_BYTES: int = 2 * 1024 * 1024,
     reader: dyn By = llm(max_output_retries=2);

enum Category {
    FOOD,
    HOUSEHOLD,
    DRINK,
    OTHER,
}

sem Category.FOOD = "Something to eat: fruit, vegetables, bread, meat, dairy food, snacks.";
sem Category.HOUSEHOLD = "Something for the home that is not eaten or drunk: cleaning things, "
    "paper goods, toiletries.";
sem Category.DRINK = "Something to drink: milk, juice, soft drinks, water, coffee, tea, beer, wine.";
sem Category.OTHER = "Anything else.";

obj ReadLine {
    has thing: str,
        quantity: float,
        unit_price: float,
        total: float,
        category: Category;
}

sem ReadLine = "One line of the receipt: one thing bought.";
sem ReadLine.thing = "The thing bought, as the receipt names it, such as 'Milk 1L'.";
sem ReadLine.quantity = "How many were bought; 1 when the receipt does not say.";
sem ReadLine.unit_price = "The price of one, in the receipt's currency.";
sem ReadLine.total = "What the line cost in all: quantity times unit price.";
sem ReadLine.category = "The kind of thing it is.";

obj ReadReceipt {
    has is_receipt: bool,
        shop: str,
        date: str,
        lines: list[ReadLine];
}

sem ReadReceipt.is_receipt = "True when the picture is a shop receipt; false for any other picture.";
sem ReadReceipt.shop = "The shop's name as printed at the top of the receipt, such as 'Greenleaf "
    "Market'.";
sem ReadReceipt.date = "The date of the purchase, written YYYY-MM-DD.";
sem ReadReceipt.lines = "Every thing bought, in the order printed; not the total, tax, payment or "
    "change lines.";

obj Photo {
    has path: str,
        data: bytes,
        ctype: str;
}

obj PhotoError(Exception) {
    has message: str;
}

def read_receipt(photo: File) -> ReadReceipt by reader;

sem read_receipt = "Read a photo of a shop receipt: the shop, the date and every line bought, each "
    "with a category.";
sem read_receipt.photo = "The photo of the receipt.";

def use_model(name: str);
def check_photo(path: str) -> Photo;
def read_photo(photo: Photo) -> ReadReceipt;
