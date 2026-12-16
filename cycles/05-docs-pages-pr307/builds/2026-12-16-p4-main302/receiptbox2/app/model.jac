"""What Receiptbox talks about: a receipt as the model reads it, the rows it reports, and the ways it fails."""

enum Category {
    FOOD,
    HOUSEHOLD,
    DRINK,
    OTHER,
}

obj ReadLine {
    has thing: str,
        qty: float,
        unit_price: float,
        total: float,
        category: Category;
}

obj ReadReceipt {
    has shop: str,
        date: str,
        lines: list[ReadLine];
}

obj ShopRow {
    has name: str,
        receipts: int,
        spent: int;
}

obj ReceiptRow {
    has id: int,
        shop: str,
        date: str,
        lines: int,
        total: int;
}

obj LineRow {
    has receipt: int,
        date: str,
        shop: str,
        thing: str,
        category: str,
        qty: float,
        unit: int,
        total: int;
}

obj Total {
    has key: str,
        spent: int;
}

obj PriceAt {
    has shop: str,
        lowest: int,
        highest: int,
        bought: int;
}

obj ThingPrices {
    has thing: str,
        shops: list[PriceAt];
}

obj NotFound(Exception) {}

obj BadPhoto(Exception) {}

obj ModelUnusable(Exception) {
    has why: str;

    def __str__ -> str;
}

sem Category.FOOD = "Something to eat: bread, milk, fruit, meat, coffee beans, cereal.";
sem Category.HOUSEHOLD = "For the home and cleaning: soap, detergent, paper towels, bin bags.";
sem Category.DRINK = "Something to drink as bought: juice, cola, water, beer, wine.";
sem Category.OTHER = "Anything that is none of the others.";
sem ReadLine = "One line of the receipt: one thing bought.";
sem ReadLine.thing = "The thing bought, as the receipt names it, in normal capitalisation (Milk "
    "1L, Paper towels).";
sem ReadLine.qty = "How many were bought; 1 when the receipt gives no count.";
sem ReadLine.unit_price = "The price of one, as a number without a currency sign.";
sem ReadLine.total = "What the line cost in all, as a number without a currency sign.";
sem ReadLine.category = "Which kind of thing it is.";
sem ReadReceipt.shop = "The shop's name, in normal capitalisation (Greenleaf Market, not GREENLEAF "
    "MARKET).";
sem ReadReceipt.date = "The date of the purchase, as YYYY-MM-DD.";
sem ReadReceipt.lines = "Every thing bought, in the receipt's order. Totals, tax, payment and "
    "change lines are not things bought.";
