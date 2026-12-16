"""What the AI does: read a pasted recipe into a draft to review and save, and suggest substitutes for an allergen."""

import from stdjac { ByError, RemoteRejected }

obj ReadItem {
    has name: str,
        quantity: float,
        unit: str,
        is_recipe: bool,
        price_per_unit: float,
        allergens: list[str];
}

obj ReadRecipe {
    has name: str,
        servings: int,
        steps: list[str],
        items: list[ReadItem];
}

obj Idea {
    has ingredient: str,
        substitute: str,
        reason: str;
}

def read_recipe(text: str, larder: list[str], recipes: list[str]) -> ReadRecipe by llm();

def suggest(
    recipe: str, allergen: str, ingredients: list[str], steps: list[str]
) -> list[Idea] by llm();

sem read_recipe = "Turn a recipe the user pasted as plain text into a structured recipe: its name, "
    "how many servings it makes, every ingredient with its quantity, and its method as steps. Keep "
    "to what the text says; don't invent ingredients.";
sem read_recipe.text = "The recipe exactly as the user pasted it.";
sem read_recipe.larder = "Ingredients already in the user's larder, each written as 'name (unit)'. "
    "When the recipe uses one of these, give exactly that name and its quantity in that unit.";
sem read_recipe.recipes = "Recipes the user already keeps, such as a sauce or a dough. When the "
    "recipe uses one of these as a component, give exactly that name, set is_recipe, and give the "
    "quantity in servings of it.";
sem ReadRecipe.name = "The recipe's name, short, in title case.";
sem ReadRecipe.servings = "How many servings the recipe makes; 4 if the text doesn't say.";
sem ReadRecipe.steps = "The method, one instruction per item, in order, without numbering.";
sem ReadItem.name = "The ingredient's plain name, singular where natural, without quantity or "
    "preparation (\"Onion\", not \"2 onions, diced\"). A larder or recipe name exactly as given "
    "when it is one of those.";
sem ReadItem.quantity = "How much the recipe uses, in the unit given, more than 0. Estimate vague "
    "amounts: a pinch of salt is 1 g, a splash is 15 ml.";
sem ReadItem.unit = "One of g, ml or piece, and nothing else. Convert cups, spoons, ounces and "
    "pounds: solids to g, liquids to ml. Countable things such as eggs, onions or garlic cloves "
    "are piece. Use 'serving' only for a recipe the user keeps.";
sem ReadItem.is_recipe = "True only when this is one of the user's own recipes from the recipes "
    "list.";
sem ReadItem.price_per_unit = "For an ingredient not in the larder, a rough typical supermarket "
    "price in US dollars for one unit (one g, one ml or one piece). 0 for a larder ingredient or a "
    "recipe.";
sem ReadItem.allergens = "Which of exactly these the ingredient contains: gluten, dairy, egg, "
    "nuts, soy, fish. Empty when it contains none.";
sem suggest = "Suggest substitutes for the ingredients of a recipe that bring in an allergen, so "
    "the dish can be made without it. Give one or two practical substitutes for each ingredient, "
    "each free of the allergen, that work in this dish.";
sem suggest.recipe = "The dish's name.";
sem suggest.allergen = "The allergen to avoid.";
sem suggest.ingredients = "The ingredients that bring the allergen in.";
sem suggest.steps = "The dish's method, for context.";
sem Idea.ingredient = "The ingredient being replaced, exactly as given.";
sem Idea.substitute = "What to use instead, with the amount relative to the original where it "
    "differs.";
sem Idea.reason = "One short sentence on why it works in this dish.";

def to_draft(read: ReadRecipe) -> Draft;

def merge_items(items: list[DraftItem]) -> list[DraftItem];

def explain(e: Exception) -> str;

def:prot read_pasted(text: str) -> ImportOutcome;

def:prot save_draft(draft: Draft) -> RecipeSummary;

def:prot suggest_substitutes(recipe_id: str, allergen: str) -> SubOutcome;
