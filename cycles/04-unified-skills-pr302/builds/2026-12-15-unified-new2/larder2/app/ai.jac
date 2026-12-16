"""The AI helpers: reading a pasted recipe into a draft to review, and suggesting substitutes for an allergen."""

import from stdjac { ByError }

obj LarderItem {
    has name: str,
        unit: str;
}

obj ReadIngredient {
    has name: str,
        larder_match: str,
        quantity: float,
        unit: str,
        price_per_unit: float,
        allergens: list[str];
}

obj ReadRecipe {
    has name: str,
        servings: int,
        steps: list[str],
        ingredients: list[ReadIngredient];
}

obj Culprit {
    has ingredient: str,
        brought_by: str;
}

obj Suggestion {
    has ingredient: str,
        substitute: str,
        reason: str;
}

obj Suggestions {
    has items: list[Suggestion];
}

sem ReadRecipe.name = "The dish's name, short, as a cook would title it.";
sem ReadRecipe.servings = "How many servings the recipe makes; 4 when the text does not say.";
sem ReadRecipe.steps = "The method, one instruction per item, in order, without numbering.";
sem ReadRecipe.ingredients = "Every ingredient the text lists, once each.";
sem ReadIngredient.name = "The ingredient's plain name, singular, without quantity or preparation "
    "(e.g. 'Plain flour', 'Egg').";
sem ReadIngredient.larder_match = "The exact name of the larder item this is, when one of the "
    "larder's items is the same ingredient; otherwise an empty string.";
sem ReadIngredient.quantity = "The amount the recipe uses, converted into `unit`. Estimate a "
    "sensible amount when the text is vague (a pinch of salt is about 1 g).";
sem ReadIngredient.unit = "Exactly one of 'g', 'ml' or 'piece'. When larder_match is set, the "
    "matched larder item's unit. Solids by weight in g, liquids in ml, countable things like eggs "
    "or onions in piece.";
sem ReadIngredient.price_per_unit = "A typical supermarket price in US dollars for one unit (one "
    "g, one ml or one piece), e.g. flour about 0.002 per g, milk about 0.001 per ml, an egg about "
    "0.3 per piece.";
sem ReadIngredient.allergens = "Which of 'gluten', 'dairy', 'egg', 'nuts', 'soy', 'fish' this "
    "ingredient contains; empty when none.";

def read_recipe(text: str, larder: list[LarderItem]) -> ReadRecipe by llm(max_output_retries=2);

sem read_recipe = "Turn a recipe pasted as plain text into a structured recipe. Match its "
    "ingredients to the cook's larder where they are the same ingredient, and express every "
    "quantity in g, ml or piece.";
sem read_recipe.text = "The recipe exactly as the cook pasted it.";
sem read_recipe.larder = "The ingredients already in the cook's larder, each with the unit its "
    "quantities are counted in.";

sem Suggestion.ingredient = "The ingredient being replaced, named exactly as given in culprits.";
sem Suggestion.substitute = "What to use instead, with how much relative to the original when it "
    "differs (e.g. '1 tbsp ground flaxseed + 3 tbsp water per egg').";
sem Suggestion.reason = "One short sentence on why it works in this dish.";

def suggest_swaps(
    recipe: str, steps: list[str], allergen: str, culprits: list[Culprit]
) -> Suggestions by llm(max_output_retries=2);

sem suggest_swaps = "Suggest substitutes, free of the allergen, for each ingredient that brings "
    "the allergen into the recipe. Give one or two suggestions per ingredient, practical for a "
    "home cook. Prefer substitutes free of every allergen among gluten, dairy, egg, nuts, soy and "
    "fish; when a suggestion does contain one of them (soy milk, almond milk), say so in its "
    "reason.";
sem suggest_swaps.recipe = "The dish's name.";
sem suggest_swaps.steps = "How the dish is made, for context.";
sem suggest_swaps.allergen = "The allergen the cook wants to avoid.";
sem suggest_swaps.culprits = "The ingredients that bring the allergen in, each with the used "
    "recipe it comes through ('' when the dish uses it directly).";

def ai_failure(what: str, err: Exception) -> str;

def pick_unit(unit: str) -> str;

def:prot read_pasted_recipe(text: str) -> DraftResult;

def:prot save_draft(draft: RecipeDraft) -> Outcome;

def:prot suggest_substitutes(recipe_id: str, allergen: str) -> SubstituteResult;
