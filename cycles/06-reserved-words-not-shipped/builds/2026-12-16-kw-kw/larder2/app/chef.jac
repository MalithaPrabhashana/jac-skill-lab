"""The AI cook: it reads a pasted recipe into a draft to review, and suggests swaps for an allergen's ingredients."""

import from stdjac { Effort }

obj KnownIngredient {
    has name: str,
        unit: str;
}

obj ReadItem {
    has name: str,
        quantity: float,
        unit: str,
        larder_match: str,
        recipe_match: str,
        allergens: list[str],
        note: str;
}

obj ReadRecipe {
    has name: str,
        servings: int,
        steps: list[str],
        items: list[ReadItem];
}

obj Culprit {
    has ingredient: str,
        in_recipe: str;
}

sem KnownIngredient = "An ingredient already in the cook's larder, with the one unit its "
    "quantities are measured in.";

sem ReadItem = "One line of the recipe's ingredient list.";
sem ReadItem.name = "The ingredient's name, short and capitalised, without quantities or "
    "preparation, e.g. 'Plain flour', 'Red onion'. If larder_match is set, exactly that name.";
sem ReadItem.quantity = "How much the recipe uses, converted to `unit`. Convert cups, spoons, "
    "pounds and ounces with typical kitchen densities (1 tbsp = 15 ml, 1 tsp = 5 ml, 1 cup flour = "
    "125 g, 1 cup sugar = 200 g, 1 cup liquid = 240 ml). For 'a pinch' or 'to taste' use a small "
    "sensible amount such as 1 g.";
sem ReadItem.unit = "One of 'g', 'ml' or 'piece'. If larder_match or recipe_match is set, the "
    "matched item's unit ('servings' for a recipe). Liquids in ml, solids by weight in g, "
    "countable things (eggs, onions, cloves of garlic, lemons) as piece.";
sem ReadItem.larder_match = "The exact name of the larder ingredient this line is, if one of the "
    "given larder ingredients is clearly the same thing (ignore case, plurals and small wording "
    "differences); otherwise an empty string.";
sem ReadItem.recipe_match = "The exact name of one of the cook's own recipes if this line is that "
    "recipe (a sauce, a dough, a stock); otherwise an empty string. Then quantity is in servings "
    "of it.";
sem ReadItem.allergens = "Which of exactly these the ingredient contains: gluten, dairy, egg, "
    "nuts, soy, fish. Lowercase, an empty list if none. Butter and cheese are dairy; wheat flour, "
    "pasta and bread are gluten; soy sauce is soy and gluten; anchovies and fish sauce are fish; "
    "peanuts and tree nuts are nuts.";
sem ReadItem.note = "Preparation or detail worth keeping from the line, e.g. 'finely chopped', or "
    "an empty string.";

sem ReadRecipe = "A recipe read from text a cook pasted.";
sem ReadRecipe.name = "The recipe's title. If the text has none, a short descriptive name.";
sem ReadRecipe.servings = "How many servings the recipe makes, as written; if it doesn't say, a "
    "sensible guess between 1 and 12.";
sem ReadRecipe.steps = "The method as separate steps, each one or two sentences, in order, without "
    "numbering.";
sem ReadRecipe.items = "Every ingredient the recipe lists, in order. Leave out water unless it is "
    "measured and matters.";

sem Culprit = "An ingredient that brings the allergen into the dish, and the recipe it is used in.";
sem Culprit.ingredient = "The ingredient's name.";
sem Culprit.in_recipe = "The recipe, the dish itself or one it uses such as a sauce, that uses the "
    "ingredient.";

def read_recipe(text: str, larder: list[KnownIngredient], recipes: list[str]) -> ReadRecipe by llm(
    max_tokens=8000, max_output_retries=2, effort=Effort.LOW
);

sem read_recipe = "Read a recipe a home cook pasted, and return it as structured data. Match each "
    "ingredient to one already in their larder where it is clearly the same ingredient, so the "
    "larder doesn't fill with duplicates, and use the larder ingredient's unit. Never invent "
    "ingredients the text does not mention.";
sem read_recipe.text = "The recipe as the cook pasted it: a title, ingredients with quantities, "
    "and a method, in any layout.";
sem read_recipe.larder = "The ingredients already in the cook's larder.";
sem read_recipe.recipes = "The names of the cook's own recipes, which a pasted recipe may use as "
    "an ingredient.";

def suggest_swaps(dish: str, allergen: str, culprits: list[Culprit]) -> list[Swap] by llm(
    max_tokens=3000, max_output_retries=2, effort=Effort.LOW
);

sem suggest_swaps = "Suggest substitutes so a home cook can make the dish without the allergen. "
    "Give one or two practical substitutes for each culprit ingredient, available in an ordinary "
    "supermarket, that keep the dish working. Every substitute must be free of the allergen.";
sem suggest_swaps.dish = "The dish being cooked.";
sem suggest_swaps.allergen = "The allergen to avoid: one of gluten, dairy, egg, nuts, soy, fish.";
sem suggest_swaps.culprits = "The ingredients that bring the allergen in.";

def to_draft(read: ReadRecipe, larder: list[IngredientInfo], recipes: list[RecipeCard]) -> Draft;

def culprits_of(paths: list[list[str]], dish: str) -> list[Culprit];
