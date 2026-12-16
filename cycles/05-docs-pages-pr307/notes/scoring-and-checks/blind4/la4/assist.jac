"""The AI helpers: a pasted recipe read into a draft to review and save, and substitutes for an allergen's ingredients."""

import from stdjac { ByError, RemoteRejected }

obj ReadItem {
    has name: str,
        quantity: float,
        unit: str,
        is_recipe: bool,
        price_per_unit: float,
        allergens: list[str],
        original: str;
}

obj ReadRecipe {
    has name: str,
        servings: int,
        steps: list[str],
        items: list[ReadItem];
}

obj Culprit {
    has ingredient: str,
        reached_through: str;
}

obj Swap {
    has ingredient: str,
        reached_through: str,
        substitute: str,
        reason: str;
}

obj SwapPlan {
    has suggestions: list[Swap];
}

def read_recipe(text: str, larder: list[str], recipes: list[str]) -> ReadRecipe by llm(
    max_output_retries=2
);

sem read_recipe = "Read a recipe a home cook pasted as plain text into a structured recipe. Give "
    "every ingredient line as one item, with its quantity converted to grams (g), millilitres (ml) "
    "or pieces (piece): weigh dry goods in g, measure liquids in ml, and count whole things such "
    "as eggs, onions or cloves in piece. When the text gives no amount (\"salt to taste\"), "
    "estimate a small sensible one. Split the method into short steps, one action each. Keep the "
    "recipe's own name, or give it a short one.";
sem read_recipe.text = "The recipe exactly as the cook pasted it.";
sem read_recipe.larder = "Ingredients already in the cook's larder, each as 'Name (unit)'. When an "
    "item is one of these, use that exact name and that unit, converting the quantity to it.";
sem read_recipe.recipes = "Recipes the cook has already saved. When an item is one of these (a "
    "sauce, a dough), use that exact name, set is_recipe, and give the quantity in servings of it.";

sem ReadRecipe.name = "The dish's name.";
sem ReadRecipe.servings = "How many servings the recipe makes; 4 when the text does not say.";
sem ReadRecipe.steps = "The method as short steps, in order, without numbering.";
sem ReadRecipe.items = "Everything the recipe uses, one per ingredient line.";
sem ReadItem.name = "The ingredient's plain name, capitalised, without quantity or preparation "
    "(\"Onion\", not \"1 onion, finely diced\").";
sem ReadItem.quantity = "How much the recipe uses, in the unit given, as a number greater than 0.";
sem ReadItem.unit = "One of g, ml or piece; servings of a saved recipe are given as piece.";
sem ReadItem.is_recipe = "True only when the item is one of the cook's saved recipes.";
sem ReadItem.price_per_unit = "A typical supermarket price in US dollars for one unit (one g, one "
    "ml or one piece) of this ingredient, such as 0.002 for flour per g or 0.3 for an egg.";
sem ReadItem.allergens = "Which of gluten, dairy, egg, nuts, soy and fish the ingredient contains, "
    "by those exact lowercase words; empty when none.";
sem ReadItem.original = "The ingredient line as written in the pasted text.";

def suggest_swaps(dish: str, allergen: str, culprits: list[Culprit]) -> SwapPlan by llm(
    max_output_retries=2
);

sem suggest_swaps = "Suggest substitutes so a home cook can make a dish without an allergen. Give "
    "one or two practical substitutes for each ingredient that brings the allergen in; each "
    "substitute must itself be free of the allergen. The reason says in one short sentence why it "
    "works in this dish (texture, flavour, how it behaves when cooked) and any change to quantity.";
sem suggest_swaps.dish = "The dish being made.";
sem suggest_swaps.allergen = "The allergen to avoid.";
sem suggest_swaps.culprits = "The ingredients that bring the allergen in, each with the recipe it "
    "is reached through.";
sem Swap.ingredient = "The ingredient being replaced, exactly as named in the culprits.";
sem Swap.reached_through = "The culprit's reached_through, copied exactly, so the cook knows which "
    "use it replaces.";
sem Swap.substitute = "What to use in its place.";
sem Swap.reason = "One short sentence: why it works here.";

def larder_lines -> list[str];

def draft_from(read: ReadRecipe) -> Draft;

def ai_failure(what: str, e: Exception) -> str;

def:prot import_recipe(text: str) -> Draft;

def:prot save_draft(draft: Draft) -> RecipeDetail;

def:prot suggest_substitutes(recipe_id: str, allergen: str) -> SubstituteAnswer;
