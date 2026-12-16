"""The AI helpers: reading a pasted recipe into a draft to review, and suggesting substitutes for an allergen."""

import from stdjac { ByError, RemoteRejected }

enum Allergen {
    GLUTEN,
    DAIRY,
    EGG,
    NUTS,
    SOY,
    FISH,
}

enum Measure {
    G,
    ML,
    PIECE,
    SERVING,
}

obj ReadItem {
    has original: str,
        name: str,
        larder_match: str,
        recipe_match: str,
        quantity: float,
        unit: Measure,
        price_per_unit: float,
        allergens: list[Allergen];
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

sem Allergen = "One of the six allergens the larder tracks.";
sem Allergen.GLUTEN = "Wheat, barley, rye, spelt and anything made from them: flour, bread, pasta, "
    "soy sauce brewed with wheat.";
sem Allergen.DAIRY = "Milk from animals and what is made from it: butter, cream, cheese, yoghurt.";
sem Allergen.EGG = "Eggs and what holds them: mayonnaise, fresh egg pasta.";
sem Allergen.NUTS = "Tree nuts and peanuts, and what is made from them.";
sem Allergen.SOY = "Soybeans and what is made from them: tofu, soy sauce, miso.";
sem Allergen.FISH = "Fish and what is made from it: anchovies, fish sauce.";
sem Measure = "The unit a quantity is in.";
sem Measure.G = "Grams, for what is weighed.";
sem Measure.ML = "Millilitres, for liquids.";
sem Measure.PIECE = "A count of whole things: eggs, lemons, cloves of garlic.";
sem Measure.SERVING = "Servings of another of the user's recipes; only for an item that names one "
    "in recipe_match.";
sem ReadItem = "One thing the recipe uses.";
sem ReadItem.original = "The line or phrase of the pasted text this item comes from, as written.";
sem ReadItem.name = "The ingredient's plain name, capitalised, without quantity or preparation "
    "(Plain flour, Butter, Egg). When it matches the larder, the larder entry's name exactly.";
sem ReadItem.larder_match = "The exact name of the larder ingredient this is, as listed in the "
    "larder (without the unit in brackets); empty when the larder has nothing that is the same "
    "ingredient.";
sem ReadItem.recipe_match = "The exact name of one of the user's recipes this item is (a sauce, a "
    "dough); empty when it is not one of them.";
sem ReadItem.quantity = "How much, converted to the unit: for a larder match, into that "
    "ingredient's unit (cups and spoons of flour into grams, a stick of butter into grams); a "
    "pinch is 1 g; to taste is a small sensible amount.";
sem ReadItem.unit = "G, ML or PIECE; the larder ingredient's own unit for a larder match; SERVING "
    "only for a recipe match.";
sem ReadItem.price_per_unit = "For a new ingredient, a typical supermarket price in US dollars for "
    "one unit (one gram, one millilitre or one piece), such as 0.002 for flour per gram; 0 for a "
    "match.";
sem ReadItem.allergens = "Which of the six allergens this ingredient contains; empty when none.";
sem ReadRecipe.name = "The dish's name, short and capitalised.";
sem ReadRecipe.servings = "How many servings the recipe makes, as stated, or a sensible guess of "
    "at least 1.";
sem ReadRecipe.steps = "The method, one instruction per item, in order, without numbering.";
sem ReadRecipe.items = "Every ingredient the recipe uses, each once, in the order given.";
sem Swap.ingredient = "The ingredient being replaced, written exactly as it is given in culprits, "
    "with its bracket.";
sem Swap.substitute = "What to use instead, with how much relative to the original if it differs "
    "(for example: 'Olive oil, three quarters of the amount').";
sem Swap.reason = "One short sentence: why it works in this dish and that it is free of the "
    "allergen.";

def read_recipe(text: str, larder: list[str], recipes: list[str]) -> ReadRecipe by llm(
    max_output_retries=2
);

sem read_recipe = "Turn a recipe pasted as plain text into a structured recipe. Match each "
    "ingredient to the user's larder when it is the same ingredient (ignore case, plurals and "
    "minor wording), or to one of the user's recipes when the text uses that dish, and otherwise "
    "describe it as a new ingredient.";
sem read_recipe.text = "The recipe as the user pasted it.";
sem read_recipe.larder = "The ingredients already in the user's larder, each as 'Name (unit)'.";
sem read_recipe.recipes = "The names of the user's own recipes.";

def find_swaps(
    dish: str, allergen: str, culprits: list[str], steps: list[str]
) -> list[Swap] by llm(max_output_retries=2);

sem find_swaps = "Suggest a substitute for each of the culprits, the ingredients that bring the "
    "allergen into the dish: one suggestion per culprit, each free of that allergen and suited to "
    "how the dish is made.";
sem find_swaps.dish = "The dish's name.";
sem find_swaps.allergen = "The allergen to remove.";
sem find_swaps.culprits = "The ingredients that bring the allergen in, each with the recipe it "
    "comes through.";
sem find_swaps.steps = "The dish's method, for context.";

def draft_item(item: ReadItem) -> DraftItem;

def ai_problem(e: Exception) -> str;

def:prot read_pasted(text: str) -> DraftReply;

def:prot save_draft(draft: Draft) -> RecipeView;

def:prot suggest_substitutes(recipe_id: str, allergen: str) -> SuggestionReply;
