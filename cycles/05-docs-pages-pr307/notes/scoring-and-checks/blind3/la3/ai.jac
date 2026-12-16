"""The AI features: reading a pasted recipe into a draft to review, saving it, and suggesting allergen substitutes."""

import from stdjac { ByError }

obj LarderEntry {
    has name: str,
        unit: str;
}

obj ParsedItem {
    has name: str,
        quantity: float,
        unit: str,
        larder_name: str,
        allergens: list[str],
        price_per_unit: float;
}

obj ParsedRecipe {
    has name: str,
        servings: int,
        steps: list[str],
        items: list[ParsedItem];
}

obj Culprit {
    has ingredient: str,
        through: str;
}

obj Swap {
    has ingredient: str,
        substitute: str,
        reason: str;
}

obj SwapPlan {
    has swaps: list[Swap];
}

def read_recipe(text: str, larder: list[LarderEntry]) -> ParsedRecipe by llm(max_output_retries=2);

sem read_recipe = "Turn a recipe a home cook pasted as plain text into a structured recipe. Use "
    "every ingredient the text lists, once each, and the steps in order. Match each ingredient to "
    "the cook's larder where it is the same food.";
sem read_recipe.text = "The recipe as the cook pasted it.";
sem read_recipe.larder = "The ingredients already in the cook's larder, each with the unit it is "
    "measured in.";
sem ParsedRecipe.name = "The recipe's name, short, as a cook would title it.";
sem ParsedRecipe.servings = "How many servings the recipe makes; 4 when the text does not say.";
sem ParsedRecipe.steps = "The method, one instruction per item, without numbering.";
sem ParsedRecipe.items = "Every ingredient the recipe uses.";
sem ParsedItem.name = "The ingredient's plain name, singular, without quantities or preparation "
    "(\"Plain flour\", \"Egg\", \"Whole milk\").";
sem ParsedItem.larder_name = "The exact name of the larder ingredient that is the same food, "
    "copied from the larder list; an empty string when the larder has no such ingredient.";
sem ParsedItem.unit = "One of g, ml or piece: the matched larder ingredient's unit when there is a "
    "match; otherwise g for solids, ml for liquids, piece for things counted whole such as eggs.";
sem ParsedItem.quantity = "How much the recipe uses, converted into the unit (cups, spoons, ounces "
    "and pounds converted to g or ml); a sensible estimate for amounts such as 'a pinch' or 'to "
    "taste'.";
sem ParsedItem.allergens = "Which of gluten, dairy, egg, nuts, soy, fish the ingredient contains; "
    "an empty list for none.";
sem ParsedItem.price_per_unit = "A rough supermarket price in US dollars for one unit (one g, one "
    "ml or one piece).";

def suggest_swaps(dish: str, allergen: str, culprits: list[Culprit]) -> SwapPlan by llm(
    max_output_retries=2
);

sem suggest_swaps = "Suggest substitutes that keep a dish working without an allergen. Give one "
    "suggestion for each ingredient that brings the allergen in, each a common ingredient free of "
    "that allergen.";
sem suggest_swaps.dish = "The recipe being cooked.";
sem suggest_swaps.allergen = "The allergen to avoid: one of gluten, dairy, egg, nuts, soy, fish.";
sem suggest_swaps.culprits = "The ingredients that bring the allergen in, each with the recipes it "
    "comes through.";
sem Swap.ingredient = "The ingredient being replaced, named as given.";
sem Swap.substitute = "What to use instead, with a rough amount when it differs.";
sem Swap.reason = "One short sentence on why it works in this dish.";

def ai_trouble(e: ByError) -> str;

def to_draft(parsed: ParsedRecipe) -> RecipeDraft;

@limit(30, per=3600.0)
def:prot import_recipe(text: str) -> ImportResult;

def:prot save_draft(draft: RecipeDraft) -> Saved;

@limit(30, per=3600.0)
def:prot find_substitutes(recipe_id: str, allergen: str) -> SubstituteResult;
