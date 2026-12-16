"""What one receipt says: its shop, its date and each thing bought, as a reading of its photo gives it."""

enum Category {
    FOOD,
    HOUSEHOLD,
    DRINK,
    OTHER,
}

sem Category.FOOD = "Something to eat: groceries, bread, fruit, meat, snacks.";
sem Category.HOUSEHOLD = "Something for the home: cleaning, soap, paper, batteries, kitchenware.";
sem Category.DRINK = "Something to drink: water, juice, soda, coffee, tea, beer, wine. Milk is a "
    "drink.";
sem Category.OTHER = "Anything that is none of the others.";

obj LineRead {
    has thing: str,
        quantity: float,
        unit_price: float,
        amount: float,
        category: Category;
}

sem LineRead = "One line of the receipt: one thing bought.";
sem LineRead.thing = "The thing bought, as the receipt names it, without the quantity or price.";
sem LineRead.quantity = "How many were bought; 1 when the receipt does not say.";
sem LineRead.unit_price = "The price of one, as printed; the amount divided by the quantity when "
    "only the amount is printed.";
sem LineRead.amount = "What the line cost in all, as printed at its right.";
sem LineRead.category = "Which kind of thing it is.";

obj ReceiptRead {
    has shop: str,
        date: str,
        lines: list[LineRead];
}

sem ReceiptRead = "A shop receipt, read from its photo.";
sem ReceiptRead.shop = "The shop's name as printed at the top, in its usual capitalisation "
    "(Greenleaf Market, not GREENLEAF MARKET).";
sem ReceiptRead.date = "The date of the purchase as YYYY-MM-DD, or an empty string when the "
    "receipt prints none.";
sem ReceiptRead.lines = "Every thing bought, in the order printed. Not the total, tax, change or "
    "payment lines. Empty when the photo is no receipt.";
