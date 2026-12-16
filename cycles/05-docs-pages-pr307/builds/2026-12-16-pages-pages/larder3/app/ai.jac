"""The AI server: reads a pasted recipe into a draft to review and save, and suggests substitutes for an allergen."""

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
    has is_recipe: bool,
        name: str,
        servings: int,
        steps: list[str],
        items: list[ReadItem];
}

obj Culprit {
    has name: str,
        quantity: str,
        path: str;
}

obj SubstituteList {
    has suggestions: list[Suggestion];
}

sem ReadRecipe.is_recipe = "False when the text is not a recipe at all; then leave the other "
    "fields empty.";
sem ReadRecipe.name = "The dish's name, short, in title case.";
sem ReadRecipe.servings = "How many servings the recipe makes; 4 when the text does not say.";
sem ReadRecipe.steps = "The method, one instruction per item, without numbering.";
sem ReadRecipe.items = "Every ingredient the recipe uses, once each.";
sem ReadItem.name = "The ingredient's plain name, singular, without amounts or preparation, such "
    "as 'Plain flour'.";
sem ReadItem.quantity = "The amount used, in this item's unit. Convert: 1 kg = 1000 g, 1 l = 1000 "
    "ml, 1 tbsp = 15 ml or about 15 g, 1 tsp = 5 ml or about 5 g, 1 cup = 240 ml. Count whole "
    "things (eggs, onions, cloves) as pieces.";
sem ReadItem.unit = "Exactly one of 'g', 'ml' or 'piece'. When larder_name is set, the unit of "
    "that larder ingredient.";
sem ReadItem.larder_name = "The exact name of the larder ingredient this is, when one of the "
    "larder's entries is the same ingredient; otherwise an empty string.";
sem ReadItem.price_per_unit = "Your best estimate of a typical supermarket price in US dollars for "
    "ONE unit of this item's unit (one g, one ml or one piece); always more than 0, even when the "
    "text gives no price. Examples: flour 0.002 per g, milk 0.0012 per ml, egg 0.35 per piece, "
    "salt 0.001 per g, vanilla extract 0.12 per ml.";
sem ReadItem.allergens = "Which of gluten, dairy, egg, nuts, soy and fish the ingredient contains, "
    "by those exact words; empty when none.";

def read_recipe(text: str, larder: list[LarderEntry]) -> ReadRecipe by llm(
    max_tokens=4000, max_output_retries=2
);

sem read_recipe = "Read a recipe a home cook pasted as plain text into a structured recipe. Match "
    "each ingredient to the cook's larder where it is the same ingredient, and use that entry's "
    "unit.";
sem read_recipe.text = "The recipe as pasted.";
sem read_recipe.larder = "The ingredients already in the cook's larder, each with the unit it is "
    "measured in.";

def find_substitutes(dish: str, allergen: str, ingredients: list[Culprit]) -> SubstituteList by llm(
    max_tokens=2000, max_output_retries=2
);

sem find_substitutes = "Suggest substitutes, free of the allergen, for each ingredient that brings "
    "the allergen into the dish. Give one or two practical substitutes per ingredient that keep "
    "the dish working. A substitute never contains the allergen. Prefer substitutes that bring in "
    "none of the other tracked allergens (gluten, dairy, egg, nuts, soy, fish); when one does, say "
    "which in its reason.";
sem find_substitutes.dish = "The dish being cooked.";
sem find_substitutes.allergen = "The allergen to avoid.";
sem find_substitutes.ingredients = "The ingredients that bring the allergen in, each with its "
    "amount and the sub-recipe path it is used through.";

def ai_trouble(e: Exception) -> str;

def:prot parse_recipe(text: str) -> DraftAnswer;

def:prot save_draft(draft: RecipeDraft) -> Outcome;

def culprits_of(
    r: Recipe, allergen: str, scale: float, trail: list[str], seen: list[str]
) -> list[Culprit];

def:prot suggest_substitutes(recipe_id: str, allergen: str) -> SubstituteAnswer;
