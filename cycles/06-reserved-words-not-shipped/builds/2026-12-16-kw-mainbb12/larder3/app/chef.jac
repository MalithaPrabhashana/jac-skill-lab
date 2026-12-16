"""The AI cook: reads a pasted recipe into a structured draft, and suggests substitutes for what brings an allergen in."""

obj ReadItem {
    has name: str,
        quantity: float,
        unit: str,
        price_per_unit: float,
        allergens: list[str];
}

obj ReadRecipe {
    has name: str,
        servings: int,
        steps: list[str],
        items: list[ReadItem];
}

obj Suggestion {
    has ingredient: str,
        substitute: str,
        reason: str;
}

obj Suggestions {
    has items: list[Suggestion];
}

def read_recipe(text: str, larder: list[str]) -> ReadRecipe by llm();

def suggest_substitutes_for(
    recipe: str, allergen: str, ingredients: list[str], steps: list[str]
) -> Suggestions by llm();

sem read_recipe = "Read a recipe a home cook pasted as plain text into a structured recipe. List "
    "every ingredient with its quantity, and the method as short steps in order. When an "
    "ingredient is the same as one already in the cook's larder, use the larder's exact name and "
    "convert the quantity to that larder ingredient's unit. Otherwise use a short, generic "
    "ingredient name (e.g. 'Plain flour', 'Egg') and one of the units g, ml or piece, converting "
    "cups, spoons, ounces and pounds to g or ml. Count whole items such as eggs, onions or lemons "
    "in piece.";
sem read_recipe.text = "The recipe exactly as the cook pasted it.";
sem read_recipe.larder = "The ingredients already in the cook's larder, each as 'name (unit)'.";
sem ReadRecipe.name = "The recipe's name; invent a short fitting one if the text has none.";
sem ReadRecipe.servings = "How many servings it makes; 4 if the text does not say.";
sem ReadRecipe.steps = "The method, one instruction per item, without numbering.";
sem ReadRecipe.items = "Every ingredient the recipe uses, once each.";
sem ReadItem.name = "The ingredient's name: the larder's exact name when it is a larder ingredient.";
sem ReadItem.quantity = "How much of it, in the unit given, as a number greater than 0.";
sem ReadItem.unit = "Exactly one of: g, ml, piece.";
sem ReadItem.price_per_unit = "A typical supermarket price in US dollars for one unit (one g, one "
    "ml or one piece).";
sem ReadItem.allergens = "Which of these the ingredient contains: gluten, dairy, egg, nuts, soy, "
    "fish. Empty if none.";

sem suggest_substitutes_for = "Suggest substitutes for the ingredients that bring an allergen into "
    "a recipe, so a cook can make it free of that allergen. Give one practical, widely available "
    "substitute for each ingredient listed, which itself does not contain the allergen.";
sem suggest_substitutes_for.recipe = "The recipe's name.";
sem suggest_substitutes_for.allergen = "The allergen to remove.";
sem suggest_substitutes_for.ingredients = "The ingredients that bring the allergen in, each with "
    "the sub-recipe it comes from.";
sem suggest_substitutes_for.steps = "The recipe's steps, for context.";
sem Suggestion.ingredient = "The ingredient being replaced, named exactly as given.";
sem Suggestion.substitute = "What to use instead, with a quantity hint if it differs (e.g. 'Oat "
    "milk, same amount').";
sem Suggestion.reason = "One short sentence on why it works in this recipe.";
