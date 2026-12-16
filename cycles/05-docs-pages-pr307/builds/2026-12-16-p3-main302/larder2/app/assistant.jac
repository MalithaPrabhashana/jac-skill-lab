"""The AI endpoints: a pasted recipe read into a draft to review and save, and substitutes for an allergen's ingredients."""

import from stdjac { ByError, Effort }

obj ReadItem {
    has name: str,
        kind: str,
        existing: str,
        quantity: float,
        unit: str,
        price_per_unit: float,
        allergens: list[str];
}

sem ReadItem.name = "The ingredient as a cook would name it on a shopping list, without quantities "
    "or preparation, e.g. 'Plain flour', 'Egg', 'Whole milk'.";
sem ReadItem.kind = "'recipe' when the line is one of the cook's own recipes from the list given, "
    "otherwise 'ingredient'.";
sem ReadItem.existing = "The exact name, copied from the lists given, of the larder ingredient or "
    "recipe this line is; an empty string when none of them is the same thing.";
sem ReadItem.quantity = "How much the recipe uses, converted into the unit: grams for solids, "
    "millilitres for liquids, a count for whole items; for a recipe, the number of its servings. "
    "Estimate sensibly when the text says 'a pinch' or 'to taste'.";
sem ReadItem.unit = "One of 'g', 'ml' or 'piece'. For an existing larder ingredient, that "
    "ingredient's unit. For a recipe, 'piece'.";
sem ReadItem.price_per_unit = "For a new ingredient, a typical supermarket price in US dollars for "
    "one unit (one gram, one millilitre or one piece), e.g. 0.002 for flour per gram. 0 for "
    "existing ones and recipes.";
sem ReadItem.allergens = "For a new ingredient, which of gluten, dairy, egg, nuts, soy, fish it "
    "contains, lowercase; empty when none.";

obj ReadRecipe {
    has name: str,
        servings: int,
        steps: list[str],
        items: list[ReadItem];
}

sem ReadRecipe.name = "The recipe's title, short.";
sem ReadRecipe.servings = "How many servings it makes, a whole number; 4 when the text does not "
    "say.";
sem ReadRecipe.steps = "The method as separate steps, each one or two plain sentences, in order, "
    "without numbering.";
sem ReadRecipe.items = "Every ingredient line of the recipe, once each.";

def read_recipe(text: str, larder: list[str], own_recipes: list[str]) -> ReadRecipe by llm(
    effort=Effort.LOW, max_output_retries=2
);

sem read_recipe = "Turn a recipe a home cook pasted as plain text into a structured recipe. Match "
    "its ingredients to the cook's larder where they are the same thing (plain flour and "
    "all-purpose flour are the same; butter and margarine are not), and to the cook's own recipes "
    "when the text uses one, such as a sauce or a dough they keep.";
sem read_recipe.text = "The recipe as pasted.";
sem read_recipe.larder = "The ingredients already in the cook's larder, each as 'name (unit)'.";
sem read_recipe.own_recipes = "The cook's own recipes, each as 'name (makes N servings)'.";

obj Swap {
    has ingredient: str,
        substitute: str,
        reason: str;
}

sem Swap.ingredient = "The ingredient being replaced, named as given.";
sem Swap.substitute = "What to use instead, with an amount relative to the original where it "
    "differs, e.g. '1 tbsp ground flaxseed + 3 tbsp water per egg'.";
sem Swap.reason = "One short sentence on why it works in this dish; if the substitute contains "
    "another of gluten, dairy, egg, nuts, soy or fish, say which.";

obj Swaps {
    has swaps: list[Swap];
}

sem Swaps.swaps = "One or two substitutes for each ingredient given, best first.";

def suggest_swaps(
    recipe: str, allergen: str, ingredients: list[str], steps: list[str]
) -> Swaps by llm(effort=Effort.LOW, max_output_retries=2);

sem suggest_swaps = "Suggest substitutes, free of the allergen, for the ingredients of a home "
    "recipe that bring that allergen in. Each substitute must itself be free of the allergen and "
    "suit how the ingredient is used in the dish. Prefer substitutes free of all of gluten, dairy, "
    "egg, nuts, soy and fish.";
sem suggest_swaps.recipe = "The dish's name.";
sem suggest_swaps.allergen = "The allergen to avoid.";
sem suggest_swaps.ingredients = "The ingredients that bring the allergen in, each with the recipe "
    "inside the dish it belongs to.";
sem suggest_swaps.steps = "The dish's method, for context.";

def ai_trouble(e: Exception) -> str;

def draft_from(read: ReadRecipe) -> Draft;

def:prot import_recipe(text: str) -> DraftResult;

def parse_amount(text: str, what: str) -> float;

def parse_price(text: str, what: str) -> float;

def:prot save_draft(draft: Draft) -> Outcome;

def:prot suggest_substitutes(recipe_id: str, allergen: str) -> SubstituteResult;
