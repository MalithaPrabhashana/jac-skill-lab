"""What a language model does for the cook: read a pasted recipe into a draft, and suggest substitutes for an allergen."""

import from stdjac { ByError }

obj KnownItem {
    has name: str,
        unit: str,
        kind: str,
        makes: int = 0;
}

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

obj Swap {
    has ingredient: str,
        substitute: str,
        reason: str;
}

obj SwapList {
    has swaps: list[Swap];
}

sem KnownItem = "Something already in the cook's larder.";
sem KnownItem.makes = "For a recipe, how many servings one batch of it makes; 0 for an ingredient.";
sem KnownItem.kind = "'ingredient', or 'recipe' for a recipe the cook already keeps, used in "
    "servings.";
sem KnownItem.unit = "The unit its quantities are in: g, ml or piece for an ingredient, serving "
    "for a recipe.";

sem ReadRecipe.name = "The dish's name, short, in title case.";
sem ReadRecipe.servings = "How many servings the recipe makes; 4 if the text does not say.";
sem ReadRecipe.steps = "The method, one instruction per item, in order, without numbering.";
sem ReadRecipe.items = "Everything the recipe uses, one item each, in the order the text lists "
    "them.";

sem ReadItem.name = "The ingredient's name. When it is the same thing as an item of the larder, "
    "use exactly that item's name. Otherwise a short, plain grocery name such as 'Plain flour', "
    "'Unsalted butter', 'Eggs', without quantities or preparation words.";
sem ReadItem.quantity = "How much the recipe uses, in this item's unit. For a recipe of the larder "
    "it is a number of its servings: estimate what share of one batch the text's amount is and "
    "multiply by the servings the batch makes (half a batch of a 4-serving sauce is 2); usually "
    "between 0.5 and 8. Convert cups, spoons, ounces and pounds: 1 cup is 240 ml, 1 tbsp 15 ml, 1 "
    "tsp 5 ml, 1 oz 28 g, 1 lb 454 g; for dry goods measured by volume, give grams (1 cup flour is "
    "125 g, 1 cup sugar 200 g, 1 cup butter 227 g). Something to taste, such as salt, gets a small "
    "sensible amount.";
sem ReadItem.unit = "One of g, ml, piece, or serving. A larder item keeps its own unit. Solids are "
    "g, liquids ml, things counted whole (eggs, cloves, lemons) piece. serving only for a recipe "
    "of the larder.";
sem ReadItem.price_per_unit = "For a new ingredient, a typical supermarket price in US dollars for "
    "one unit (one gram, one millilitre or one piece), such as 0.002 for flour per gram or 0.35 "
    "for one egg. 0 for a larder item.";
sem ReadItem.allergens = "Which of gluten, dairy, egg, nuts, soy and fish the ingredient contains, "
    "by those exact lowercase words; peanuts and tree nuts are nuts, shellfish is fish. Empty if "
    "none.";

sem read_recipe = "Turn a recipe a home cook pasted as plain text into a structured recipe. Match "
    "ingredients to the cook's larder where they are the same thing, and describe the rest as new "
    "ingredients.";
sem read_recipe.text = "The recipe as pasted: a title, ingredients and a method, in any layout.";
sem read_recipe.larder = "What the cook already keeps: ingredients, and recipes such as sauces or "
    "doughs.";

sem Swap.ingredient = "The ingredient being replaced, exactly as named in the list given.";
sem Swap.substitute = "The replacement, with an amount relative to the original where it helps "
    "(e.g. '1 tbsp ground flaxseed + 3 tbsp water per egg').";
sem Swap.reason = "One short sentence: why it works in this dish and what changes in taste or "
    "texture.";

sem suggest_swaps = "Suggest substitutes for the ingredients that bring an allergen into a recipe, "
    "so the dish no longer contains it. One swap per listed ingredient; each substitute must "
    "itself be free of the allergen and practical for a home cook. Prefer substitutes that bring "
    "in none of the other listed allergens (gluten, dairy, egg, nuts, soy, fish); when one does, "
    "say which in its reason.";
sem suggest_swaps.recipe = "The dish's name.";
sem suggest_swaps.allergen = "The allergen to remove: gluten, dairy, egg, nuts, soy or fish.";
sem suggest_swaps.ingredients = "The ingredients that bring the allergen in, each with the recipe "
    "it is in.";
sem suggest_swaps.everything = "Everything else the dish uses, for context.";

def read_recipe(text: str, larder: list[KnownItem]) -> ReadRecipe by llm(
    max_tokens=4000, max_output_retries=2
);

def suggest_swaps(
    recipe: str, allergen: str, ingredients: list[str], everything: list[str]
) -> SwapList by llm(max_tokens=1500, max_output_retries=2);

def known_items -> list[KnownItem];

def to_line(item: ReadItem) -> DraftLine;

def merge_lines(lines: list[DraftLine]) -> list[DraftLine];

def friendly(e: Exception) -> str;

def:prot draft_from_text(text: str) -> DraftResult;

def:prot save_draft(draft: RecipeDraft) -> Outcome;

def:prot suggest_substitutes(recipe_id: str, allergen: str) -> SubstituteResult;
