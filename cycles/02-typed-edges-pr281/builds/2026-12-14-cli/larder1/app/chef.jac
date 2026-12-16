"""The kitchen's AI: it reads a pasted recipe into a draft to review, saves a reviewed draft, and suggests substitutes."""

import from stdjac { ByError }

obj ReadItem {
    has text: str,
        name: str,
        quantity: float,
        unit: str,
        larder_match: str,
        recipe_match: str,
        allergens: list[str],
        price_per_unit: float;
}

obj ReadRecipe {
    has name: str,
        servings: int,
        steps: list[str],
        items: list[ReadItem];
}

obj SwapIdea {
    has ingredient: str,
        substitute: str,
        reason: str;
}

obj SwapPlan {
    has ideas: list[SwapIdea];
}

def read_recipe(text: str, larder: list[str], recipes: list[str]) -> ReadRecipe by llm();

def find_swaps(
    dish: str, allergen: str, ingredients: list[str], steps: list[str]
) -> SwapPlan by llm();

def friendly(e: Exception) -> str;

def draft_from(read: ReadRecipe) -> RecipeDraft;

def:prot parse_recipe(text: str) -> DraftResult;

def:prot save_draft(draft: RecipeDraft) -> Outcome;

def:prot suggest_substitutes(recipe_id: str, allergen: str) -> SubstituteResult;

sem read_recipe = "Read a recipe a home cook pasted as plain text into a structured recipe.\n"
    "Keep the cook's own wording for the name and the steps; drop ingredient lists, headings and "
    "chatter from the steps.\n"
    "List every ingredient once, in the order the text gives them, merging repeats.\n"
    "Each item's quantity is in the unit it is stored in: grams (g), millilitres (ml) or pieces "
    "(piece).\n"
    "Convert cups, spoons, ounces, pounds, litres and the like into g or ml (for example 1 cup "
    "flour = 125 g,\n"
    "1 tbsp butter = 14 g, 1 cup milk = 240 ml, 1 tsp salt = 6 g); count eggs, onions, cloves and "
    "the like in pieces.\n"
    "Where an item matches an ingredient already in the cook's larder, give its name exactly as "
    "listed in larder_match\n"
    "and use that ingredient's unit; otherwise leave larder_match empty.\n"
    "Where an item is a whole recipe the cook already keeps (a sauce, a dough), give its name "
    "exactly in recipe_match,\n"
    "with the quantity in servings of it; otherwise leave recipe_match empty.\n"
    "Never invent ingredients the text does not mention.";
sem read_recipe.text = "The recipe exactly as the cook pasted it.";
sem read_recipe.larder = "The ingredients already in the cook's larder, each as 'name (unit)'.";
sem read_recipe.recipes = "The names of the recipes the cook already keeps.";
sem ReadRecipe.name = "The dish's name, short, as a cook would title it.";
sem ReadRecipe.servings = "How many servings the recipe makes; 4 when the text does not say.";
sem ReadRecipe.steps = "The method, one step per entry, without numbering.";
sem ReadItem.text = "The ingredient line as it appears in the text.";
sem ReadItem.name = "A plain, singular ingredient name, capitalised, without quantity or "
    "preparation (e.g. 'Plain flour').";
sem ReadItem.quantity = "The amount, converted into the unit given in 'unit'; 1 when the text "
    "gives none (e.g. 'salt to taste').";
sem ReadItem.unit = "One of: g, ml, piece. For a larder match, that ingredient's unit; for a "
    "recipe match, 'piece'.";
sem ReadItem.larder_match = "The exact name of the matching larder ingredient, or an empty string.";
sem ReadItem.recipe_match = "The exact name of the matching kept recipe, or an empty string.";
sem ReadItem.allergens = "Which of gluten, dairy, egg, nuts, soy, fish this ingredient contains; "
    "an empty list for none.";
sem ReadItem.price_per_unit = "A rough supermarket price in US dollars for one unit (one g, one ml "
    "or one piece).";

sem find_swaps = "Suggest substitutes so a home cook can make a dish without one allergen.\n"
    "For each ingredient listed, which brings the allergen in, suggest one practical substitute "
    "that is free of that allergen\n"
    "and of the other common allergens where possible, and give a short reason (one sentence, "
    "under 25 words)\n"
    "about why it works in this dish and any adjustment to make.";
sem find_swaps.dish = "The dish's name.";
sem find_swaps.allergen = "The allergen to avoid.";
sem find_swaps.ingredients = "The ingredients that bring the allergen in, each with the recipe it "
    "is used in.";
sem find_swaps.steps = "The dish's method, for context.";
sem SwapIdea.ingredient = "The ingredient being replaced, by its name as given.";
sem SwapIdea.substitute = "The substitute, with a quantity hint where useful.";
sem SwapIdea.reason = "Why it works here, in one short sentence.";
