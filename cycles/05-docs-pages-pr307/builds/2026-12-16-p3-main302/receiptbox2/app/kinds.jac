"""What a receipt says once it is read: its shop, its date, and each line with the category of what was bought."""

enum Category {
    FOOD,
    HOUSEHOLD,
    DRINK,
    OTHER,
}

sem Category = "What kind of thing was bought.";
sem Category.FOOD = "Something to eat: bread, fruit, vegetables, meat, dairy such as milk, cheese "
    "and eggs, snacks.";
sem Category.HOUSEHOLD = "Something for the home that is not eaten or drunk: cleaning things, "
    "paper towels, soap, bulbs.";
sem Category.DRINK = "Something to drink other than milk: water, juice, soda, cola, coffee, tea, "
    "beer, wine.";
sem Category.OTHER = "Anything else.";

obj DraftLine {
    has thing: str,
        quantity: float,
        unit_price: float,
        amount: float,
        category: Category;
}

sem DraftLine = "One line of the receipt: one thing bought.";
sem DraftLine.thing = "The thing bought, as the receipt names it, with its size if the receipt "
    "gives one (Milk 1L).";
sem DraftLine.quantity = "How many were bought, or the weight when the line is priced by weight. 1 "
    "when not shown.";
sem DraftLine.unit_price = "The price of one, as printed on the receipt.";
sem DraftLine.amount = "What the line cost in all: the amount at the right of the line.";
sem DraftLine.category = "The kind of thing bought.";

obj Draft {
    has is_receipt: bool,
        shop: str,
        date: str,
        lines: list[DraftLine];
}

sem Draft = "A shop receipt as read from its photo.";
sem Draft.is_receipt = "False when the picture is not a shop receipt at all.";
sem Draft.shop = "The shop's name as printed at the top of the receipt.";
sem Draft.date = "The date of the purchase as YYYY-MM-DD, or an empty string when the receipt "
    "shows none.";
sem Draft.lines = "Every line of things bought, in the receipt's order. Not the total, tax, "
    "payment or change lines.";

def category_named(word: str) -> Category | None;
