"""The chef: AI that reads a pasted recipe into a draft to review, and suggests substitutes for an allergen's ingredients."""

import from stdjac { ByError, Effort }

obj Stocked {
    has name: str,
        unit: str;
}

obj ReadItem {
    has name: str,
        quantity: float,
        unit: str,
        larder_name: str,
        price_per_unit: float,
        allergens: list[str],
        note: str;
}

obj ReadRecipe {
    has is_recipe: bool,
        name: str,
        servings: int,
        steps: list[str],
        items: list[ReadItem];
}

obj Idea {
    has ingredient: str,
        substitute: str,
        reason: str;
}

obj Ideas {
    has ideas: list[Idea];
}

sem ReadItem.name = "The ingredient's plain name, singular where natural, without quantities or "
    "preparation (\"Plain flour\", \"Egg\").";
sem ReadItem.quantity = "How much of it the recipe uses, as a number in `unit`. Convert cups, "
    "spoons, ounces, pounds and the like into g, ml or pieces.";
sem ReadItem.unit = "Exactly one of: g, ml, piece. When the ingredient matches one in the larder, "
    "use that ingredient's unit and convert the quantity into it.";
sem ReadItem.larder_name = "The exact name of the larder ingredient this is, copied from the "
    "larder list, or an empty string when none of them is the same ingredient.";
sem ReadItem.price_per_unit = "For an ingredient not in the larder, a typical supermarket price in "
    "US dollars for ONE unit (one g, one ml or one piece), such as 0.002 for flour per g. 0 when "
    "it matches the larder.";
sem ReadItem.allergens = "Which of the allowed allergens this ingredient usually contains, using "
    "only words from that list: gluten for wheat, barley, rye and anything made from them (flour, "
    "bread, pasta); dairy for milk, butter, cheese, cream and yogurt; egg; nuts for tree nuts and "
    "peanuts; soy for soy beans, tofu and soy sauce; fish for fish and fish sauce. Empty when "
    "none.";
sem ReadItem.note = "Preparation or detail from the recipe worth keeping (\"finely chopped\", \"to "
    "taste\"), or an empty string.";
sem ReadRecipe.is_recipe = "False when the text is not a recipe at all.";
sem ReadRecipe.name = "The recipe's name, from the text or a short fitting one.";
sem ReadRecipe.servings = "How many servings the recipe makes; 4 when the text does not say.";
sem ReadRecipe.steps = "The method as separate, concise steps, in order, without numbering.";
sem ReadRecipe.items = "Every ingredient the recipe uses, each once.";
sem Idea.ingredient = "The recipe ingredient being replaced, exactly as named in the list of "
    "ingredients that bring the allergen.";
sem Idea.substitute = "What to use instead, with an amount hint when helpful. It must be free of "
    "the allergen, and should bring in none of gluten, dairy, egg, nuts, soy or fish where "
    "possible.";
sem Idea.reason = "One short sentence on why it works in this dish, naming any other allergen the "
    "substitute contains.";

def read_recipe(text: str, larder: list[Stocked], allergen_list: list[str]) -> ReadRecipe by llm(
    effort=Effort.LOW, max_tokens=8000, max_output_retries=2
);

sem read_recipe = "Turn a recipe a home cook pasted as plain text into a structured recipe. Match "
    "each ingredient to the cook's larder where it is the same ingredient, and describe the others "
    "so they can be added.";
sem read_recipe.text = "The recipe as pasted.";
sem read_recipe.larder = "The ingredients already in the cook's larder, each with its unit.";
sem read_recipe.allergen_list = "The only allergens to report.";

def find_substitutes(
    dish: str, allergen: str, culprits: list[str], everything: list[str]
) -> Ideas by llm(effort=Effort.LOW, max_tokens=4000, max_output_retries=2);

sem find_substitutes = "Suggest substitutes so a home cook can make this dish without the "
    "allergen. Give one or two practical substitutes for each culprit ingredient.";
sem find_substitutes.dish = "The dish's name.";
sem find_substitutes.allergen = "The allergen to avoid.";
sem find_substitutes.culprits = "The ingredients in the dish, at any depth, that contain the "
    "allergen.";
sem find_substitutes.everything = "Every ingredient in the dish, for context.";

def friendly(e: ByError) -> str;

def:prot draft_recipe(text: str) -> Draft;

def:prot save_draft(draft: Draft) -> Outcome;

def:prot substitutes(recipe_id: str, allergen: str) -> Advice;
