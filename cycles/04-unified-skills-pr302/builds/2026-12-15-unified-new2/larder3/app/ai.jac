"""The AI features: reading a pasted recipe into a draft to review and save, and suggesting allergen substitutes."""

import from stdjac { ByError }

obj ReadItem {
    has name: str,
        quantity: float,
        unit: str,
        larder_match: str,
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

sem ReadRecipe = "A recipe read from text a home cook pasted.";
sem ReadRecipe.name = "The recipe's name, short, in title case. Make one up from the dish if the "
    "text gives none.";
sem ReadRecipe.servings = "How many servings it makes, a whole number of at least 1. Guess 4 if "
    "the text does not say.";
sem ReadRecipe.steps = "The method, one step per item, in order, each a short instruction without "
    "a number in front.";
sem ReadRecipe.items = "Every ingredient the recipe uses, once each.";
sem ReadItem.name = "The ingredient's plain name, singular, without quantity or preparation "
    "(\"Onion\", not \"2 onions, diced\"). If larder_match is set, exactly that name.";
sem ReadItem.quantity = "How much the recipe uses, in the unit given: grams for g, millilitres for "
    "ml, a count for piece. Convert cups, spoons, ounces, pounds and litres. Use a small sensible "
    "amount for 'to taste' or 'a pinch'.";
sem ReadItem.unit = "Exactly one of: g, ml, piece. Solids by weight are g, liquids are ml, whole "
    "countable things (eggs, onions, cloves) are piece. If larder_match is set, the unit that "
    "larder ingredient uses.";
sem ReadItem.larder_match = "The exact name of the larder ingredient this is the same as (ignoring "
    "case and plural), or an empty string if none matches.";
sem ReadItem.price_per_unit = "For an ingredient not in the larder: a typical supermarket price in "
    "US dollars for ONE unit (one gram, one millilitre or one piece), such as 0.002 for flour per "
    "gram. 0 if it is in the larder.";
sem ReadItem.allergens = "Which of these the ingredient contains: gluten, dairy, egg, nuts, soy, "
    "fish. Empty if none. Use only these words.";

def read_recipe(text: str, larder: list[str]) -> ReadRecipe by llm(
    max_tokens=6000, max_output_retries=2
);

sem read_recipe = "Turn a recipe a home cook pasted as plain text into a structured recipe. Match "
    "its ingredients to the cook's larder where they are the same thing.";
sem read_recipe.text = "The recipe as pasted: a title, ingredients with amounts, and a method, in "
    "any layout.";
sem read_recipe.larder = "The ingredients already in the cook's larder, each as 'name (unit)'.";

sem Suggestion.ingredient = "The ingredient being replaced, exactly as named in the list given.";
sem Suggestion.substitute = "What to use instead, with an amount relative to the original if it "
    "differs (\"oat milk, same amount\").";
sem Suggestion.reason = "One short sentence: why it works in this dish and that it is free of the "
    "allergen.";

def suggest_for(
    recipe: str, steps: list[str], allergen: str, ingredients: list[str], where: list[str]
) -> Suggestions by llm(max_tokens=3000, max_output_retries=2);

sem suggest_for = "A home cook needs a dish free of one allergen. For each ingredient that brings "
    "the allergen in, suggest one practical substitute that does not contain it and suits the "
    "dish.";
sem suggest_for.recipe = "The dish's name.";
sem suggest_for.steps = "How the dish is made, for context.";
sem suggest_for.allergen = "The allergen to avoid: one of gluten, dairy, egg, nuts, soy, fish.";
sem suggest_for.ingredients = "The names of the ingredients that bring the allergen in. Give one "
    "suggestion for each, naming it exactly as written here.";
sem suggest_for.where = "Where each of those ingredients sits in the dish, as paths through its "
    "sub-recipes, for context.";

def ai_problem(e: Exception) -> str;

def:prot parse_recipe(text: str) -> DraftResult;

def:prot save_draft(draft: Draft) -> Outcome;

def:prot suggest_substitutes(recipe_id: str, allergen: str) -> SubstituteResult;
