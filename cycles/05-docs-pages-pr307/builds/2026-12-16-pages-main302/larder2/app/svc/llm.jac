"""What the larder asks a language model: a pasted recipe read into a structure, and substitute ideas for an allergen."""

obj KnownIngredient {
    has name: str,
        unit: str;
}

obj ReadItem {
    has name: str,
        quantity: float,
        unit: str,
        existing: str,
        allergens: list[str],
        price_per_unit: float;
}

obj ReadRecipe {
    has name: str,
        servings: int,
        steps: list[str],
        items: list[ReadItem];
}

obj Idea {
    has ingredient: str,
        replacement: str,
        reason: str;
}

sem KnownIngredient = "An ingredient already in the cook's larder.";
sem KnownIngredient.unit = "The unit its quantities are measured in: g, ml or piece.";

sem ReadItem = "One ingredient the recipe uses.";
sem ReadItem.name = "The ingredient's plain name, singular and without quantities or preparation, "
    "such as 'Plain flour' or 'Egg'. When it is one of the larder's ingredients, its name exactly "
    "as the larder has it.";
sem ReadItem.quantity = "How much the whole recipe uses, as a number in the unit below. Convert "
    "cups, spoons, ounces, pounds and the like: 1 cup of flour is about 125 g, 1 cup of liquid 240 "
    "ml, 1 tablespoon 15 ml or g, 1 teaspoon 5 ml or g, 1 oz 28 g, 1 lb 454 g. For 'a pinch' or "
    "'to taste' give a small sensible amount.";
sem ReadItem.unit = "Exactly one of: g, ml, piece. Use piece for things counted whole (eggs, "
    "onions, cloves of garlic, lemons). When the ingredient is one of the larder's, use the "
    "larder's unit for it.";
sem ReadItem.existing = "The larder ingredient's name exactly as given when this is the same "
    "ingredient (allowing for plurals and small wording differences), otherwise an empty string.";
sem ReadItem.allergens = "Which of gluten, dairy, egg, nuts, soy, fish the ingredient itself "
    "contains. Use only those six words; an empty list when it contains none.";
sem ReadItem.price_per_unit = "A rough supermarket price in US dollars for one unit (one g, one ml "
    "or one piece), such as 0.002 for flour per g. The cook will correct it.";

sem ReadRecipe.name = "The recipe's name, short, in title case.";
sem ReadRecipe.servings = "How many servings the recipe makes; 4 when the text does not say.";
sem ReadRecipe.steps = "The method as separate steps in order, each one or two plain sentences, "
    "without numbering.";
sem ReadRecipe.items = "Every ingredient the recipe lists, each once.";

sem Idea.ingredient = "The recipe ingredient being replaced, named exactly as given.";
sem Idea.replacement = "What to use instead, with a quantity hint when it differs, such as 'Olive "
    "oil (use 3/4 as much)'.";
sem Idea.reason = "One short sentence on why it works in this recipe: taste, texture or how it "
    "behaves when cooked.";

def read_recipe(text: str, larder: list[KnownIngredient]) -> ReadRecipe by llm(
    max_output_retries=2
);

sem read_recipe = "Turn a recipe a home cook pasted as plain text into a structured recipe. Match "
    "its ingredients to the cook's larder where they are the same ingredient, and describe the "
    "others as new ingredients. If the text is not a recipe at all, return a recipe named 'Not a "
    "recipe' with no items and no steps.";
sem read_recipe.text = "The recipe as the cook pasted it.";
sem read_recipe.larder = "The ingredients the cook already keeps, with their units.";

def suggest(recipe: str, allergen: str, sources: list[str]) -> list[Idea] by llm(
    max_output_retries=2
);

sem suggest = "Suggest substitutes so that a recipe no longer contains an allergen. For each "
    "source ingredient give one or two practical replacements that are free of that allergen and "
    "of the other five common allergens where you can, available in an ordinary supermarket.";
sem suggest.recipe = "The recipe's name.";
sem suggest.allergen = "The allergen to remove: one of gluten, dairy, egg, nuts, soy, fish.";
sem suggest.sources = "The ingredients that bring the allergen in, each with where it sits in the "
    "recipe.";
