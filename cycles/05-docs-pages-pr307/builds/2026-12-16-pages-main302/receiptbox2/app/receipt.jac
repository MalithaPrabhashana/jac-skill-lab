"""What a receipt says: its shop, its date and its lines, each with a category, as the model reads them."""

enum Category {
    FOOD,
    HOUSEHOLD,
    DRINK,
    OTHER,
}

sem Category = "What kind of thing was bought.";
sem Category.FOOD = "Something to eat: bread, milk, fruit, vegetables, meat, cheese, coffee beans, "
    "snacks.";
sem Category.HOUSEHOLD = "Something for the home: cleaning products, soap, paper towels, laundry "
    "liquid, batteries.";
sem Category.DRINK = "Something to drink, ready to drink: juice, cola, water, beer, wine.";
sem Category.OTHER = "Anything else.";

obj ReadLine {
    has thing: str,
        quantity: float,
        price: float,
        category: Category;
}

sem ReadLine = "One line of the receipt: one thing bought.";
sem ReadLine.thing = "The thing bought, as printed on the receipt but in normal capitalisation, "
    "with its size if printed (Milk 1L).";
sem ReadLine.quantity = "How many were bought, or the weight for things sold by weight. 1 when no "
    "quantity is printed.";
sem ReadLine.price = "The price of one, a plain number without a currency sign. Not the line's "
    "total.";
sem ReadLine.category = "The category the thing belongs to.";

obj ReadReceipt {
    has shop: str,
        date: str,
        lines: list[ReadLine];
}

sem ReadReceipt = "A shop receipt as printed.";
sem ReadReceipt.shop = "The shop's name as printed at the top, in title case (Greenleaf Market).";
sem ReadReceipt.date = "The date of the purchase, as YYYY-MM-DD.";
sem ReadReceipt.lines = "Every thing bought, in the order printed. Not the total, tax, payment or "
    "change lines.";
