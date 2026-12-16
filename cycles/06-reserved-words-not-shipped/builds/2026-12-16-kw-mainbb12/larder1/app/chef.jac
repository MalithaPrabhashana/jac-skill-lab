"""The AI help: reading a pasted recipe into a draft, and suggesting substitutes for an allergen's ingredients."""

import from stdjac { ByError, RemoteRejected }

obj LarderItem {
    has name: str,
        unit: str;
}

obj ReadItem {
    has name: str,
        quantity: float,
        unit: str,
        larder_match: str,
        recipe_match: str,
        price_guess: float,
        allergens: list[str];
}

obj ReadRecipe {
    has name: str,
        servings: int,
        steps: list[str],
        items: list[ReadItem];
}

sem LarderItem = "An ingredient the cook already keeps, and the unit they measure it in.";
sem ReadItem = "One thing the recipe uses.";
sem ReadItem.name = "The ingredient's plain name, singular and without amounts or preparation, "
    "such as 'Plain flour' or 'Egg'.";
sem ReadItem.quantity = "How much the recipe uses, converted into the item's unit: grams for g, "
    "millilitres for ml, a count for piece, or servings when it matches a recipe. Never 0: "
    "estimate an amount such as a pinch as a small number.";
sem ReadItem.unit = "Exactly one of 'g', 'ml' or 'piece'. When it matches a larder item, that "
    "item's unit. Weighed or solid things are g, liquids ml, things counted whole (eggs, onions, "
    "lemons) piece.";
sem ReadItem.larder_match = "The exact name of the larder item this is the same ingredient as, or "
    "'' when none is.";
sem ReadItem.recipe_match = "The exact name of the cook's own recipe this is, such as a sauce or a "
    "dough they already keep, or '' when none is. Leave larder_match '' when this is set.";
sem ReadItem.price_guess = "A typical supermarket price per one unit (per gram, per millilitre or "
    "per piece) in US dollars, such as 0.002 for flour per gram.";
sem ReadItem.allergens = "Which of gluten, dairy, egg, nuts, soy, fish the ingredient contains, by "
    "those exact words; [] for none.";
sem ReadRecipe.name = "The recipe's title, or a short fitting one when the text has none.";
sem ReadRecipe.servings = "How many servings it makes, 4 when the text does not say.";
sem ReadRecipe.steps = "The method as short steps in order, each one sentence or two, without "
    "numbering.";
sem ReadRecipe.items = "Every ingredient the recipe lists, once each.";

def read_recipe(text: str, larder: list[LarderItem], recipes: list[str]) -> ReadRecipe by llm();

sem read_recipe = "Turn a recipe a home cook pasted as plain text into a structured recipe. Match "
    "each ingredient to the cook's larder by meaning (for example 'all-purpose flour' is 'Plain "
    "flour'), and to their own recipes when the text uses one of them.";
sem read_recipe.text = "The recipe as pasted.";
sem read_recipe.larder = "The ingredients the cook already keeps.";
sem read_recipe.recipes = "The names of the cook's own recipes.";

def suggest_swaps(
    dish: str, allergen: str, ingredients: list[str], all_ingredients: list[str]
) -> list[Substitute] by llm();

sem suggest_swaps = "Suggest allergen-free substitutes for a home cook, one or two for each "
    "ingredient that brings the allergen into the dish, that keep the dish working. Name each "
    "ingredient without the part in brackets. Prefer swaps that bring in none of the other "
    "allergens (gluten, dairy, egg, nuts, soy, fish); when one does, say which in its reason.";
sem suggest_swaps.dish = "The dish's name.";
sem suggest_swaps.allergen = "The allergen to avoid.";
sem suggest_swaps.ingredients = "The ingredients that bring the allergen in, each with the used "
    "recipe it is in.";
sem suggest_swaps.all_ingredients = "Everything else the dish uses, for context.";

def ai_trouble(err: ByError) -> str;

def read_draft(text: str) -> RecipeDraft;

def swaps_for(r: Recipe, allergen: str) -> list[Substitute];
