"""The AI cook: it reads a pasted recipe into a draft to review and save, and suggests swaps for an allergen."""

import from stdjac { ByError, RemoteRejected }

enum Unit {
    G,
    ML,
    PIECE,
}

sem Unit.G = "Grams, for anything weighed: flour, butter, cheese, vegetables by weight.";
sem Unit.ML = "Millilitres, for liquids: milk, oil, stock, water.";
sem Unit.PIECE = "Whole items counted one by one: eggs, lemons, cloves of garlic, cans.";

obj Known {
    has name: str,
        unit: str;
}

sem Known.name = "Its name in the cook's larder, or the name of the cook's own recipe.";
sem Known.unit = "g, ml or piece for an ingredient; for a recipe, how many servings it makes.";

obj ReadItem {
    has name: str,
        quantity: float,
        unit: Unit,
        is_recipe: bool,
        allergens: list[str],
        typical_price: float;
}

sem ReadItem.name = "The ingredient, named plainly in the singular without any amount or unit, "
    "such as 'Plain flour' or 'Egg'. Where it is the same thing as an item in the larder or one of "
    "the cook's recipes, the name given there, exactly.";
sem ReadItem.quantity = "How much the whole recipe uses. For an ingredient, in its unit, converted "
    "where the text uses another measure (1 cup flour = 125 g, 1 cup liquid = 240 ml, 1 tbsp = 15 "
    "ml, 1 tsp = 5 ml, 1 lb = 454 g, a handful of leaves = 10 g); a pinch or 'to taste' is a small "
    "sensible amount. For one of the cook's own recipes, the number of servings of it used, judged "
    "from how many servings it makes: a quarter of a sauce that makes 4 servings is 1.";
sem ReadItem.unit = "The unit of the quantity: for an item already in the larder, that item's "
    "unit; for one of the cook's recipes, PIECE.";
sem ReadItem.is_recipe = "True only when the item is one of the cook's own recipes from the list "
    "given, such as a sauce or a dough they keep a recipe for.";
sem ReadItem.allergens = "Which of gluten, dairy, egg, nuts, soy and fish the ingredient contains, "
    "by those exact lowercase words; empty when none.";
sem ReadItem.typical_price = "A typical supermarket price in dollars: per kilogram when the unit "
    "is G, per litre when it is ML, per item when it is PIECE; 0 for one of the cook's recipes.";

obj ReadRecipe {
    has name: str,
        servings: int,
        steps: list[str],
        items: list[ReadItem];
}

sem ReadRecipe.name = "The dish's name, short, in title case.";
sem ReadRecipe.servings = "How many servings the recipe makes; 4 when the text does not say.";
sem ReadRecipe.steps = "The method, one instruction per item, in order, without numbering.";
sem ReadRecipe.items = "Everything the recipe uses, each once.";

def read_recipe(text: str, larder: list[Known], own_recipes: list[Known]) -> ReadRecipe by llm();

sem read_recipe = "Turn a recipe a home cook pasted as plain text into a structured recipe. Reuse "
    "the names of items already in their larder, and of their own recipes, wherever the text means "
    "the same thing.";
sem read_recipe.text = "The recipe as pasted: a title, ingredients with amounts, and a method, in "
    "any layout.";
sem read_recipe.larder = "The ingredients already in the cook's larder, with the unit each is "
    "measured in.";
sem read_recipe.own_recipes = "The cook's own recipes, with how many servings each makes; a dish "
    "may use one as an ingredient.";

obj Swap {
    has ingredient: str,
        substitute: str,
        reason: str;
}

sem Swap.ingredient = "The ingredient being replaced, exactly as named in the list given.";
sem Swap.substitute = "What to use instead, with an amount relative to the original where it "
    "differs.";
sem Swap.reason = "One short sentence: why it works in this dish and how it changes the result.";

def suggest_swaps(
    dish: str, allergen: str, ingredients: list[str], steps: list[str]
) -> list[Swap] by llm();

sem suggest_swaps = "Suggest substitutes, free of the allergen, for each ingredient that brings it "
    "into the dish. One or two swaps per ingredient, practical for a home cook.";
sem suggest_swaps.dish = "The dish's name.";
sem suggest_swaps.allergen = "The allergen to avoid.";
sem suggest_swaps.ingredients = "The ingredients that contain the allergen, with the recipe each "
    "is in.";
sem suggest_swaps.steps = "The dish's method, for context.";

def ai_failure(e: ByError) -> RemoteRejected;

def name_key(name: str) -> str;

def:prot draft_from_text(text: str) -> RecipeDraft;

def:prot save_draft(draft: RecipeDraft) -> str;

def:prot suggest_substitutes(recipe_id: str, allergen: str) -> list[Substitute];
