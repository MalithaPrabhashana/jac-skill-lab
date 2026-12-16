"""What AI does for the cook: read a pasted recipe into a draft to review and save, and suggest allergen substitutes."""

import from stdjac { RemoteRejected }

obj ReadItem {
    has name: str,
        kind: str,
        matches: str,
        quantity: float,
        unit: str,
        price: float,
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

def read_recipe(text: str, larder: list[str], recipes: list[str]) -> ReadRecipe by llm();

def suggest_swaps(
    dish: str, allergen: str, culprits: list[str], larder: list[str]
) -> list[Swap] by llm();

def describe_larder -> list[str];

def ai_failure(what: str, err: Exception) -> str;

def to_draft(read: ReadRecipe) -> DraftRecipe;

def:prot draft_recipe(text: str) -> DraftRecipe;

def:prot save_draft(draft: DraftRecipe) -> RecipeSummary;

def:prot suggest_substitutes(id: str, allergen: str) -> list[Suggestion];

sem read_recipe = "Read a recipe a home cook pasted as plain text and turn it into a structured "
    "recipe.\n"
    "Write the steps as short imperative sentences, one per step, without numbering.\n"
    "List every ingredient the recipe uses, once each, with its total quantity.\n"
    "Match each ingredient to one already in the cook's larder whenever it is the same food\n"
    "(e.g. 'all-purpose flour' matches 'Plain flour'), and then give its quantity in that larder "
    "ingredient's unit.\n"
    "If the text uses one of the cook's own recipes (such as a sauce or a dough they already "
    "keep), list it with kind 'recipe'.";

sem read_recipe.text = "The recipe as the cook pasted it.";

sem read_recipe.larder = "The cook's larder, one ingredient per entry, as 'name (unit)'.";

sem read_recipe.recipes = "The names of the recipes the cook already keeps.";

sem ReadRecipe.name = "The recipe's name, short, in title case.";

sem ReadRecipe.servings = "How many servings it makes; 4 if the text does not say.";

sem ReadRecipe.steps = "The method, one step per entry, without numbers.";

sem ReadRecipe.items = "Everything the recipe uses.";

sem ReadItem.name = "The ingredient's name as a shopper would say it, without quantity or "
    "preparation (e.g. 'Butter', 'Plain flour').";

sem ReadItem.kind = "'ingredient', or 'recipe' when it is one of the cook's own recipes.";

sem ReadItem.matches = "The exact name of the larder ingredient (or the cook's recipe) this is, or "
    "'' when it is new.";

sem ReadItem.quantity = "The amount used, converted to the unit: grams for 'g', millilitres for "
    "'ml', a count for 'piece', servings for a recipe. Convert cups, spoons and ounces.";

sem ReadItem.unit = "One of 'g', 'ml' or 'piece' for an ingredient (the matched larder "
    "ingredient's unit when it matches); 'servings' for a recipe.";

sem ReadItem.price = "For a new ingredient, a typical supermarket price in US dollars for ONE unit "
    "(one gram, one millilitre or one piece), e.g. 0.002 for flour per g. 0 for a matched "
    "ingredient or a recipe.";

sem ReadItem.allergens = "For a new ingredient, which of these it contains: gluten, dairy, egg, "
    "nuts, soy, fish. Empty for none.";

sem suggest_swaps = "Suggest substitutes that remove one allergen from a dish.\n"
    "Give one suggestion for each culprit ingredient, a practical swap a home cook can buy, that "
    "does not contain the allergen,\n"
    "with a short reason (one sentence) on why it works in this dish and how to use it (e.g. "
    "amount or technique).\n"
    "Prefer ingredients already in the cook's larder when they fit.";

sem suggest_swaps.dish = "The recipe's name and what it uses.";

sem suggest_swaps.allergen = "The allergen to remove.";

sem suggest_swaps.culprits = "The ingredients that bring the allergen in, each with the sub-recipe "
    "it is in.";

sem suggest_swaps.larder = "Ingredients the cook already keeps.";

sem Swap.ingredient = "The culprit ingredient being replaced, exactly as given.";

sem Swap.substitute = "What to use instead, short.";

sem Swap.reason = "One short sentence: why it works here and how to use it.";
