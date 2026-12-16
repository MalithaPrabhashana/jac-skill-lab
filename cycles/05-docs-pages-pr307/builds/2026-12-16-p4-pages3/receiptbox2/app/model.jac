"""What a receipt says, as the model reads it from a photo: the shop, the date, and each line with its category."""

enum Category {
    FOOD,
    HOUSEHOLD,
    DRINK,
    OTHER,
}

sem Category.FOOD = "Something to eat: groceries, fruit, bread, meat, dairy, snacks, sweets.";
sem Category.HOUSEHOLD = "Things for the home: cleaning, washing, paper goods, toiletries, "
    "batteries, bags.";
sem Category.DRINK = "Something to drink: water, juice, soda, coffee, tea, beer, wine, milk drinks.";
sem Category.OTHER = "Anything that is none of food, household or drink.";

obj ReadLine {
    has thing: str,
        qty: float,
        price: float,
        category: Category;
}

sem ReadLine = "One line of a receipt: one thing bought.";
sem ReadLine.thing = "What was bought, in plain lowercase words as a shopper would say it, without "
    "brand codes, sizes or prices, such as 'milk' or 'dish soap'.";
sem ReadLine.qty = "How many were bought, or the weight in kilograms when sold by weight; 1 when "
    "the receipt does not say.";
sem ReadLine.price = "What the whole line cost, as a number with no currency sign: the unit price "
    "times the quantity.";
sem ReadLine.category = "The kind of thing bought.";

obj Reading {
    has shop: str,
        date: str,
        lines: list[ReadLine];
}

sem Reading = "A shop receipt as printed on the photo.";
sem Reading.shop = "The shop's name, as printed at the top of the receipt, in its usual "
    "capitalisation.";
sem Reading.date = "The date of the purchase, written YYYY-MM-DD.";
sem Reading.lines = "Every thing bought, in the order printed. Leave out totals, subtotals, tax, "
    "change, payment and discount lines.";
