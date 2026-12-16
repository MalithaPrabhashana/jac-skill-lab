"""What a model does for the cook: read a pasted recipe into a draft to review, and suggest substitutes for an allergen."""

import from stdjac { ByError, Effort, jobj }

obj ReadItem {
    has name: str,
        quantity: float,
        unit: str,
        matches: str,
        allergens: list[str],
        price_guess: float;
}

obj ReadRecipe {
    has name: str,
        servings: int,
        steps: list[str],
        items: list[ReadItem];
}

obj Swap {
    has replaces: str,
        substitute: str,
        reason: str;
}

sem ReadItem.name = "The ingredient or sub-recipe as the recipe names it, without its quantity, in "
    "a few words.";
sem ReadItem.quantity = "How much of it the whole recipe uses: grams for unit g, millilitres for "
    "ml, a count for piece. For one of the cook's recipes, the number of servings of it, worked "
    "out from how much that recipe makes. Estimate loose amounts (a handful, a pinch, to taste) as "
    "a small weight in g.";
sem ReadItem.unit = "One of g, ml, piece, or servings when it matches one of the cook's recipes. "
    "Convert cups, spoons, ounces and pounds to g or ml.";
sem ReadItem.matches = "The exact name, as listed, of the cook's ingredient or recipe this item "
    "is, or an empty string when it is none of them. It is a match when it is the same food even "
    "if named a little differently: 'fresh mozzarella' matches 'Mozzarella', 'plain flour' matches "
    "'Flour'.";
sem ReadItem.allergens = "Which of gluten, dairy, egg, nuts, soy, fish this item contains; empty "
    "when none. Lowercase, only from that list.";
sem ReadItem.price_guess = "A rough supermarket price in US dollars for one unit (one g, one ml or "
    "one piece); 0 for a recipe.";
sem ReadRecipe.name = "The dish's name, short, in title case.";
sem ReadRecipe.servings = "How many servings the recipe makes; 4 when it does not say.";
sem ReadRecipe.steps = "The method as separate short steps, in order, each a sentence or two, "
    "without numbering.";

sem Swap.replaces = "The name of the ingredient this replaces, exactly as given.";
sem Swap.substitute = "The substitute, with a quantity or ratio when that helps, in a few words.";
sem Swap.reason = "One short sentence: why it works in this dish.";

def read_recipe(text: str, larder: list[str], recipes: list[str]) -> ReadRecipe by llm(
    max_tokens=16000, effort=Effort.LOW, max_output_retries=2
);

sem read_recipe = "Turn a recipe a home cook pasted as plain text into a structured recipe. Match "
    "each ingredient to the cook's larder or recipes when it is the same thing, and use the "
    "matched one's unit.";
sem read_recipe.text = "The recipe as pasted.";
sem read_recipe.larder = "The cook's ingredients, each as 'name (unit)'.";
sem read_recipe.recipes = "The cook's own recipes, each as 'name (makes N servings)', which the "
    "pasted recipe may use as sub-recipes, such as a sauce or a dough.";

def suggest_swaps(
    dish: str, allergen: str, culprits: list[str], others: list[str]
) -> list[Swap] by llm(max_tokens=8000, effort=Effort.LOW, max_output_retries=2);

sem suggest_swaps = "Suggest allergen-free substitutes for the ingredients that bring an allergen "
    "into a dish: one or two per culprit, practical for a home cook, never containing the "
    "allergen.";
sem suggest_swaps.dish = "The dish being cooked.";
sem suggest_swaps.allergen = "The allergen to avoid.";
sem suggest_swaps.culprits = "The ingredients that bring the allergen in, each with the sub-recipe "
    "it sits in.";
sem suggest_swaps.others = "The dish's other ingredients, for context.";

def draft_from(read: ReadRecipe) -> Draft;

def import_problem(draft: Draft) -> str;

def short_reason(message: str) -> str;

def:prot read_pasted(text: str) -> DraftResult;

def:prot save_draft(draft: Draft) -> Outcome;

def:prot substitutes(recipe_id: str, allergen: str) -> SuggestionResult;
