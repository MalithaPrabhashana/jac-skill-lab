"""The AI helpers: reading a pasted recipe into a draft to review, and suggesting substitutes for an allergen."""

import from stdjac { ByError }

obj LarderEntry {
    has name: str,
        unit: str;
}

obj ReadItem {
    has name: str,
        quantity: float,
        unit: str,
        larder_name: str,
        price_per_unit: float,
        allergens: list[str];
}

obj ReadRecipe {
    has name: str,
        servings: int,
        steps: list[str],
        items: list[ReadItem];
}

obj Swap {
    has ingredient: str,
        substitute: str,
        reason: str;
}

sem LarderEntry = "An ingredient the cook already keeps, with the unit its quantities are counted "
    "in.";
sem ReadItem = "One ingredient line of the recipe.";
sem ReadItem.name = "The ingredient's plain name, capitalised, without quantity or preparation, "
    "such as 'Plain flour'.";
sem ReadItem.quantity = "How much of it the whole recipe needs, counted in `unit`. Convert cups, "
    "spoons, pounds and ounces to grams or millilitres. Use 1 when the text gives no amount.";
sem ReadItem.unit = "Exactly one of 'g', 'ml' or 'piece'. When larder_name is set, the unit of "
    "that larder entry; otherwise g for solids, ml for liquids, piece for things counted whole, "
    "such as eggs.";
sem ReadItem.larder_name = "The name of the larder entry that is this same ingredient, copied "
    "exactly from the larder list, or an empty string when none of them is.";
sem ReadItem.price_per_unit = "A typical supermarket price in US dollars for one unit (one g, one "
    "ml or one piece) of it, such as 0.002 for flour per g.";
sem ReadItem.allergens = "Which of these it contains: gluten, dairy, egg, nuts, soy, fish. "
    "Lowercase, an empty list for none.";
sem ReadRecipe.name = "The recipe's name, as given or a short fitting one.";
sem ReadRecipe.servings = "How many servings it makes, 4 when the text does not say.";
sem ReadRecipe.steps = "The method, one instruction per item, in order, without numbering.";
sem ReadRecipe.items = "Every ingredient the recipe lists, each once.";
sem Swap.ingredient = "The ingredient of the recipe being replaced, by the name it was given.";
sem Swap.substitute = "What to use in its place, with the amount relative to the original where it "
    "differs.";
sem Swap.reason = "One short sentence on why it works in this dish.";

def read_recipe(text: str, larder: list[LarderEntry]) -> ReadRecipe by llm(max_output_retries=2);

sem read_recipe = "Read a recipe a home cook pasted into a structured recipe. Match each "
    "ingredient to the cook's larder where it is the same thing.";
sem read_recipe.text = "The recipe as pasted: a name, ingredients with amounts, and a method, in "
    "any layout.";
sem read_recipe.larder = "The ingredients the cook already has.";

def suggest_swaps(recipe: str, allergen: str, sources: list[str]) -> list[Swap] by llm(
    max_output_retries=2
);

sem suggest_swaps = "Suggest substitutes, free of the allergen, for each ingredient that brings "
    "the allergen into the dish. One or two per ingredient, as a home cook could buy them. Prefer "
    "substitutes free of all of gluten, dairy, egg, nuts, soy and fish; when one contains another "
    "of these, say which in its reason.";
sem suggest_swaps.recipe = "The dish's name.";
sem suggest_swaps.allergen = "The allergen to avoid.";
sem suggest_swaps.sources = "The ingredients that bring the allergen in, each after the "
    "sub-recipes it sits in, joined by ' › '.";

def ai_trouble(e: Exception) -> str;

def:prot draft_from_text(text: str) -> DraftReply;

def:prot save_draft(draft: Draft) -> Outcome;

def:prot suggest_substitutes(recipe_id: str, allergen: str) -> SuggestionReply;
