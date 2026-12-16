"""The AI helpers: a pasted recipe read into a draft to review, and substitutes for what brings an allergen in."""

import from stdjac { ByError, RemoteRejected }

obj PantryEntry {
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
    has name: str,
        servings: int,
        steps: list[str],
        items: list[ReadItem];
}

obj SourceLine {
    has ingredient: str,
        path: str,
        quantity: str;
}

obj Swap {
    has replaces: str,
        use_instead: str,
        reason: str;
}

obj SwapList {
    has swaps: list[Swap];
}

sem ReadItem.name = "The ingredient's plain name, singular and without quantity or preparation, "
    "such as 'Plain flour' or 'Egg'. When it matches a larder entry, use that entry's name "
    "exactly.";
sem ReadItem.quantity = "How much the whole recipe uses, in this item's unit: grams for g, "
    "millilitres for ml, a count for piece. Convert cups, spoons, ounces and pounds to g or ml.";
sem ReadItem.unit = "Exactly one of g, ml or piece. When the item matches a larder entry, use that "
    "entry's unit and convert the quantity to it.";
sem ReadItem.larder_match = "The exact name of the larder entry that is the same ingredient, or an "
    "empty string when none is.";
sem ReadItem.price_per_unit = "For a new ingredient, a typical supermarket price in US dollars for "
    "one unit (one g, one ml or one piece), such as 0.002 for flour per g. 0 for a larder match.";
sem ReadItem.allergens = "Which of gluten, dairy, egg, nuts, soy and fish the ingredient contains, "
    "as those exact lowercase words; empty when none.";
sem ReadRecipe.name = "The recipe's name, short, in title case.";
sem ReadRecipe.servings = "How many servings the recipe makes, as written, or a sensible guess of "
    "at least 1.";
sem ReadRecipe.steps = "The method, one instruction per item, in order, without numbering.";
sem ReadRecipe.items = "Every ingredient the recipe lists, once each.";

def read_recipe(text: str, larder: list[PantryEntry]) -> ReadRecipe by llm(max_output_retries=2);

sem read_recipe = "Turn a recipe a home cook pasted as plain text into a structured recipe. Match "
    "ingredients to the cook's larder where they are the same thing, and describe the rest as new "
    "ingredients.";
sem read_recipe.text = "The recipe as the cook pasted it.";
sem read_recipe.larder = "The ingredients the cook already keeps, each with its unit.";

sem Swap.replaces = "The ingredient being replaced, exactly as named in the list given.";
sem Swap.use_instead = "The substitute, as a short ingredient name and amount where useful.";
sem Swap.reason = "One short sentence on why it works in this dish.";

def suggest_swaps(
    recipe: str, allergen: str, sources: list[SourceLine], steps: list[str]
) -> SwapList by llm(max_output_retries=2);

sem suggest_swaps = "Suggest substitutes, free of the allergen, for each ingredient that brings "
    "that allergen into the recipe. Give one or two practical swaps per ingredient that keep the "
    "dish working.";
sem suggest_swaps.recipe = "The recipe's name.";
sem suggest_swaps.allergen = "The allergen to avoid.";
sem suggest_swaps.sources = "The ingredients that bring the allergen in, each with the chain of "
    "recipes it comes through and how much is used.";
sem suggest_swaps.steps = "The recipe's method, for context.";

def ai_problem(e: Exception) -> str;

def:prot read_pasted(text: str) -> Draft;

def:prot save_draft(draft: Draft) -> RecipeSummary;

def:prot suggest_substitutes(recipe_id: str, allergen: str) -> Suggestions;
