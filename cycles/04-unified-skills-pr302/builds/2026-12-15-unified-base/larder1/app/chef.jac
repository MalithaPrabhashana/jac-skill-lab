"""The AI helpers: turning pasted text into a recipe draft, and suggesting substitutes for an allergen."""

import from stdjac { ByError, RemoteRejected }

obj LarderEntry {
    has name: str,
        unit: str;
}

obj ReadItem {
    has name: str,
        quantity: float,
        unit: str,
        larder_match: str,
        price_per_unit: float,
        allergens: list[str];
}

obj ReadRecipe {
    has is_recipe: bool,
        name: str,
        servings: int,
        steps: list[str],
        items: list[ReadItem];
}

obj Swap {
    has ingredient: str,
        substitute: str,
        reason: str;
}

def read_recipe(text: str, larder: list[LarderEntry]) -> ReadRecipe by llm();

sem read_recipe = "Turn a recipe a home cook pasted as plain text into a structured recipe. Keep "
    "the cook's own wording for the steps, one step per entry, without numbering. List every "
    "ingredient once. When an ingredient is the same food as an entry of the larder, set "
    "larder_match to that entry's name exactly as written there and give the quantity in that "
    "entry's unit. Otherwise set larder_match to an empty string, pick the unit g for solids, ml "
    "for liquids or piece for things counted, and convert the recipe's measure to it (1 cup flour "
    "is about 125 g, 1 cup liquid is 240 ml, 1 tbsp is 15 ml or about 15 g, 1 tsp is 5 ml or about "
    "5 g, 1 lb is 454 g, 1 oz is 28 g). An amount such as 'a pinch' or 'to taste' becomes a small "
    "sensible quantity.";
sem read_recipe.text = "The recipe exactly as the user pasted it.";
sem read_recipe.larder = "The ingredients already in the user's larder, each with the unit its "
    "quantities are given in.";
sem ReadRecipe.is_recipe = "False when the text is not a recipe at all; then the other fields may "
    "be empty.";
sem ReadRecipe.name = "The recipe's name, short, in title case.";
sem ReadRecipe.servings = "How many servings the recipe makes, a whole number of at least 1; guess "
    "from the amounts when the text does not say.";
sem ReadRecipe.steps = "The method, one step per entry.";
sem ReadRecipe.items = "Every ingredient the recipe uses.";
sem ReadItem.name = "The ingredient's plain name, such as 'Plain flour' or 'Whole milk', without "
    "amounts or preparation notes.";
sem ReadItem.quantity = "How much the recipe uses, in the unit given, greater than zero.";
sem ReadItem.unit = "Exactly one of: g, ml, piece. When larder_match is set, the unit of that "
    "larder entry.";
sem ReadItem.larder_match = "The exact name of the larder entry that is this same food, or an "
    "empty string when none is.";
sem ReadItem.price_per_unit = "A typical supermarket price in US dollars for one unit (one g, one "
    "ml or one piece), such as 0.002 for flour per g.";
sem ReadItem.allergens = "Which of these the ingredient contains: gluten, dairy, egg, nuts, soy, "
    "fish. Use only those words; an empty list when it has none.";

def suggest_swaps(
    recipe: str, allergen: str, culprits: list[str], sources: list[str], others: list[str]
) -> list[Swap] by llm();

sem suggest_swaps = "Suggest substitutes, free of the allergen, for the ingredients of a home "
    "recipe that bring that allergen in. Give one suggestion for each culprit ingredient, two when "
    "there are good alternatives. Each substitute must itself be free of the allergen and should "
    "work in this dish.";
sem suggest_swaps.recipe = "The recipe's name, and the recipes inside it.";
sem suggest_swaps.allergen = "The allergen to avoid: one of gluten, dairy, egg, nuts, soy, fish.";
sem suggest_swaps.culprits = "The names of the ingredients that bring the allergen in.";
sem suggest_swaps.sources = "Where each culprit sits: which recipe inside the dish uses it.";
sem suggest_swaps.others = "The dish's other ingredients, for context.";
sem Swap.ingredient = "The culprit being replaced, its name copied exactly from culprits.";
sem Swap.substitute = "The substitute, with a quantity hint when it differs, such as 'Olive oil "
    "(use 3/4 the amount)'.";
sem Swap.reason = "One short sentence on why it works in this dish.";

def ai_problem(err: Exception) -> str;

def:prot ai_read_recipe(text: str) -> RecipeDraft;

def:prot ai_substitutes(recipe_id: str, allergen: str) -> SubstituteResult;
