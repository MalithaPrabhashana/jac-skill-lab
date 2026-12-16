"""The AI cook: reading a pasted recipe into a draft to review, and suggesting substitutes for an allergen."""

import from stdjac { ByError }

obj ReadItem {
    has name: str,
        is_recipe: bool,
        quantity: float,
        unit: str,
        allergens: list[str],
        note: str;
}

obj ReadRecipe {
    has name: str,
        servings: int,
        steps: list[str],
        items: list[ReadItem];
}

obj Swap {
    has replaces: str,
        suggestion: str,
        reason: str;
}

obj Swaps {
    has swaps: list[Swap];
}

sem ReadItem = "One thing the recipe uses: an ingredient, or one of the cook's own recipes.";
sem ReadItem.name = "The ingredient's name. When it is an ingredient of the cook's larder, or one "
    "of the cook's recipes, write that name exactly as it is listed; otherwise a short, plain name "
    "such as 'Plain flour', without the quantity.";
sem ReadItem.is_recipe = "True only when this is one of the cook's own recipes from the list "
    "given, such as a sauce or a dough they already keep.";
sem ReadItem.quantity = "How much the recipe uses, as a number in the unit given. Convert cups, "
    "spoons, ounces and pounds to g or ml. A count of things is in pieces. For one of the cook's "
    "recipes, the number of its servings used.";
sem ReadItem.unit = "One of g, ml or piece for an ingredient, and servings for one of the cook's "
    "recipes. When the ingredient is in the larder, use the unit the larder lists for it. Use "
    "piece only for things counted whole, such as eggs, garlic cloves, lemons or tins; convert "
    "cups, spoons, ounces, pounds and pinches to g or ml.";
sem ReadItem.allergens = "Which of gluten, dairy, egg, nuts, soy, fish this ingredient contains, "
    "in lowercase. Empty when none, and for one of the cook's recipes.";
sem ReadItem.note = "A short note when the amount had to be guessed or converted, such as 'to "
    "taste, guessed 2 g' or '1 cup ≈ 240 ml'; empty otherwise.";
sem ReadRecipe.name = "The dish's name, short and plain.";
sem ReadRecipe.servings = "How many servings the recipe makes; 4 when it does not say.";
sem ReadRecipe.steps = "The method, one step per item, in order, each a sentence or two, without "
    "numbering.";
sem ReadRecipe.items = "Everything the recipe uses, each once.";

def read_recipe(text: str, larder: list[str], own_recipes: list[str]) -> ReadRecipe by llm(
    max_tokens=6000, max_output_retries=2
);

sem read_recipe = "Read a recipe a home cook pasted as plain text into a structured recipe: its "
    "name, servings, steps, and each thing it uses with a quantity. Match ingredients to the "
    "cook's larder by meaning (for example 'all-purpose flour' is 'Plain flour'), and use the "
    "larder's name and unit for a match.";
sem read_recipe.text = "The recipe as the cook pasted it.";
sem read_recipe.larder = "The ingredients the cook already has, each as 'name (unit)'.";
sem read_recipe.own_recipes = "The names of recipes the cook already keeps, which this recipe may "
    "use.";
sem Swap.replaces = "The ingredient being replaced, exactly as it was given.";
sem Swap.suggestion = "The substitute, with how much to use if it differs from the original, in a "
    "few words.";
sem Swap.reason = "One short sentence: why it works in this dish and that it is free of the "
    "allergen.";
sem Swaps.swaps = "One or two substitutes for each ingredient given.";

def suggest_swaps(
    dish: str, allergen: str, ingredients: list[str], steps: list[str]
) -> Swaps by llm(max_tokens=3000, max_output_retries=2);

sem suggest_swaps = "Suggest substitutes, free of the allergen, for the ingredients of a dish that "
    "bring the allergen in. Each substitute must itself be free of the allergen and suit how the "
    "ingredient is used in the dish.";
sem suggest_swaps.dish = "The dish's name.";
sem suggest_swaps.allergen = "The allergen to avoid: one of gluten, dairy, egg, nuts, soy, fish.";
sem suggest_swaps.ingredients = "The ingredients that bring the allergen in.";
sem suggest_swaps.steps = "The dish's method, for context.";

def ai_trouble(e: ByError) -> str;

def bare_name(name: str) -> str;

def draft_from(read: ReadRecipe) -> Draft;

def:prot read_pasted(text: str) -> DraftReply;

def:prot save_draft(draft: Draft) -> Saved;

def:prot suggest_substitutes(recipe_id: str, allergen: str) -> SubstituteReply;
