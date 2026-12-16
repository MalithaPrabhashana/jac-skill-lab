"""The AI helpers: read a pasted recipe into a draft to review, save a reviewed draft, and suggest allergen substitutes."""

import from stdjac { ByError, Effort }

glob MAX_PASTE: int = 20000;

obj LarderEntry {
    has name: str,
        unit: str;
}

obj ReadItem {
    has name: str,
        quantity: float,
        unit: str,
        larder_match: str,
        typical_price: float,
        allergens: list[str];
}

obj ReadRecipe {
    has name: str,
        servings: int,
        steps: list[str],
        items: list[ReadItem];
}

obj SubIdea {
    has replaces: str,
        suggestion: str,
        reason: str;
}

def read_recipe(text: str, larder: list[LarderEntry]) -> ReadRecipe by llm(
    max_tokens=16000, effort=Effort.LOW, max_output_retries=2
);
def find_substitutes(
    dish: str, allergen: str, bringing_it: list[str], also_in_dish: list[str]
) -> list[SubIdea] by llm(max_tokens=12000, effort=Effort.LOW, max_output_retries=2);
def short_reason(err: Exception) -> str;
def:prot read_pasted(text: str) -> DraftReply;
def:prot save_draft(draft: DraftRecipe) -> Outcome;
def:prot suggest_substitutes(recipe_id: str, allergen: str) -> SubstituteReply;

sem read_recipe = "Read a recipe a home cook pasted as plain text into a structured recipe. Keep "
    "every ingredient line, in the order written. Write each step as one short instruction.";
sem read_recipe.text = "The recipe exactly as pasted: a title, ingredients and method, in any "
    "layout.";
sem read_recipe.larder = "The ingredients the cook already keeps, each with the unit they count it "
    "in.";
sem ReadRecipe.name = "The dish's name, as a short title.";
sem ReadRecipe.servings = "How many servings the recipe makes; 4 when it does not say.";
sem ReadRecipe.steps = "The method, one step per item, without numbers.";
sem ReadItem.name = "The ingredient's plain name, without quantity or preparation, such as 'Plain "
    "flour' or 'Unsalted butter'.";
sem ReadItem.larder_match = "The exact name of the larder ingredient that is the same thing, or an "
    "empty string when none is.";
sem ReadItem.unit = "One of g, ml or piece: the matched larder ingredient's unit when there is a "
    "match, else the most natural of the three.";
sem ReadItem.quantity = "The amount the whole recipe uses, converted into unit: e.g. 1 cup flour = "
    "125 g, 1 tbsp butter = 14 g, 1 cup milk = 240 ml, 1 tsp = 5 ml, 2 large eggs = 2 piece. A "
    "small guess for 'to taste' or 'a pinch'.";
sem ReadItem.typical_price = "A rough typical supermarket price in US dollars for ONE unit (one g, "
    "one ml or one piece), e.g. flour 0.002, butter 0.012, an egg 0.35.";
sem ReadItem.allergens = "Which of gluten, dairy, egg, nuts, soy, fish the ingredient contains; "
    "empty when none.";
sem find_substitutes = "Suggest substitutes that are free of the allergen for each ingredient that "
    "brings it into the dish. One or two suggestions per ingredient, practical for a home cook, "
    "that keep the dish working.";
sem find_substitutes.dish = "The recipe's name.";
sem find_substitutes.allergen = "The allergen to avoid.";
sem find_substitutes.bringing_it = "The ingredients that bring the allergen in, each with the "
    "recipe it is in.";
sem find_substitutes.also_in_dish = "The dish's other ingredients, for context.";
sem SubIdea.replaces = "The ingredient being replaced, named as given.";
sem SubIdea.suggestion = "The substitute, with how much to use if it differs (e.g. 'Olive oil, 3/4 "
    "the amount').";
sem SubIdea.reason = "One short sentence on why it works here and is free of the allergen.";
