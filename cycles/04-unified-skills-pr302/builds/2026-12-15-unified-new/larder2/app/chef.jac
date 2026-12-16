"""The AI cook: it reads a pasted recipe into a draft to review, saves a reviewed draft, and suggests allergen swaps."""

import from stdjac { ByError }

obj KnownIngredient {
    has name: str,
        unit: str;
}

obj ReadItem {
    has name: str,
        quantity: float,
        unit: str,
        said: str,
        larder_name: str,
        is_recipe: bool,
        price_per_unit: float,
        allergens: list[str];
}

obj ReadRecipe {
    has name: str,
        servings: int,
        steps: list[str],
        items: list[ReadItem];
}

obj Culprit {
    has ingredient: str,
        inside: str;
}

obj Swap {
    has replaces: str,
        suggestion: str,
        amount: str,
        reason: str;
}

def read_recipe(
    text: str, larder: list[KnownIngredient], my_recipes: list[str], allergen_names: list[str]
) -> ReadRecipe by llm(max_tokens=8000, max_output_retries=2);

sem read_recipe = "You turn a recipe a home cook pasted as plain text into a structured recipe. "
    "List every ingredient the text uses as one item, with its quantity converted to grams (g), "
    "millilitres (ml) or pieces (piece). When an item is one of the cook's larder ingredients, set "
    "larder_name to that ingredient's exact name and give the quantity in that ingredient's unit. "
    "When an item is one of the cook's own recipes (a sauce, a dough, a stock), set is_recipe and "
    "larder_name to that recipe's exact name, and give the quantity in servings of it. Otherwise "
    "leave larder_name empty and estimate a typical supermarket price per unit in US dollars. "
    "Split the method into short steps, in order, without numbering them.";

sem read_recipe.text = "The recipe exactly as the cook pasted it.";

sem read_recipe.larder = "The ingredients the cook already has, each with the unit its quantities "
    "are counted in.";

sem read_recipe.my_recipes = "The names of the cook's own recipes, which the pasted recipe may use.";

sem read_recipe.allergen_names = "The only allergens to report, by these exact names.";

sem ReadRecipe.name = "The dish's name, short and in title case.";

sem ReadRecipe.servings = "How many servings the recipe makes; 4 when the text does not say.";

sem ReadRecipe.steps = "The method, one instruction per step, without step numbers.";

sem ReadItem.name = "The ingredient's plain name, singular where natural, without the quantity or "
    "preparation (e.g. 'Plain flour', 'Egg', 'Onion').";

sem ReadItem.quantity = "How much the recipe uses, as a number in the item's unit. For an item 'to "
    "taste', a small sensible amount.";

sem ReadItem.unit = "One of: g, ml, piece; or servings when is_recipe. For a larder ingredient, "
    "that ingredient's unit.";

sem ReadItem.said = "The quantity as the text wrote it, e.g. '2 cups' or '1 large'.";

sem ReadItem.larder_name = "The exact name of the matching larder ingredient or own recipe, or "
    "empty when it matches none.";

sem ReadItem.is_recipe = "True only when the item is one of the cook's own recipes.";

sem ReadItem.price_per_unit = "For a new ingredient, an estimated price in US dollars for one unit "
    "(one gram, one millilitre or one piece). 0 for a matched item.";

sem ReadItem.allergens = "Which of the given allergens this ingredient contains, by their exact "
    "names; empty when none.";

def suggest_swaps(
    dish: str, steps: list[str], allergen: str, culprits: list[Culprit]
) -> list[Swap] by llm(max_tokens=4000, max_output_retries=2);

sem suggest_swaps = "A home cook needs the dish free of one allergen. For each ingredient that "
    "brings the allergen in, suggest one or two substitutes that do not contain it and suit the "
    "dish. Keep each reason to one short sentence on why it works here.";

sem suggest_swaps.dish = "The dish's name.";

sem suggest_swaps.steps = "The dish's method, for context.";

sem suggest_swaps.allergen = "The allergen to avoid.";

sem suggest_swaps.culprits = "The ingredients that bring the allergen in, each with the sub-recipe "
    "it is inside, if any.";

sem Swap.replaces = "The exact name of the ingredient this replaces, from the culprits.";

sem Swap.suggestion = "The substitute ingredient.";

sem Swap.amount = "How much to use in place of the original, briefly, e.g. 'same weight' or '1 "
    "tbsp per egg'.";

sem Swap.reason = "One short sentence on why it works in this dish.";

def ai_trouble(e: Exception) -> str;

def to_draft(read: ReadRecipe) -> Draft;

def draft_problem(d: Draft) -> str;

def:prot parse_recipe(text: str) -> DraftResult;

def:prot save_draft(draft: Draft) -> Outcome;

def:prot suggest_substitutes(recipe_id: str, allergen: str) -> SwapResult;
