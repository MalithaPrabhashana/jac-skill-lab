"""The AI helpers: reading a pasted recipe into a draft to review and save, and suggesting allergen substitutes."""

import from stdjac { ByError, RemoteRejected }

obj LarderEntry {
    has name: str,
        unit: str;
}

obj DraftItem {
    has name: str,
        kind: str = "ingredient",
        match_id: str = "",
        quantity: float = 1.0,
        unit: str = "g",
        price: float = 0.0,
        allergens: list[str] = [],
        note: str = "";
}

obj DraftRecipe {
    has name: str,
        servings: int = 1,
        steps: list[str] = [],
        items: list[DraftItem] = [];
}

obj ParseResult {
    has ok: bool,
        error: str = "",
        draft: DraftRecipe | None = None;
}

obj Culprit {
    has ingredient: str,
        quantity: float,
        unit: str,
        within: str = "";
}

obj Substitute {
    has ingredient: str,
        substitute: str,
        reason: str;
}

obj SwapIdea {
    has ingredient: str,
        within: str = "",
        substitute: str,
        reason: str;
}

obj SubstituteResult {
    has ok: bool,
        error: str = "",
        allergen: str = "",
        suggestions: list[SwapIdea] = [];
}

sem LarderEntry = "An ingredient the cook already keeps, and the unit they measure it in.";

sem DraftItem = "One thing the recipe uses: an ingredient, or another of the cook's recipes.";
sem DraftItem.name = "The ingredient's name. Use the larder's exact name when it is one of the "
    "larder's ingredients, else a short plain name such as 'Plain flour' or 'Eggs', singular where "
    "natural, with no quantity or preparation in it.";
sem DraftItem.kind = "'recipe' only when it is one of the cook's own recipes named in `recipes`, "
    "used whole; otherwise 'ingredient'.";
sem DraftItem.match_id = "Always the empty string.";
sem DraftItem.quantity = "How much the recipe uses, in `unit`, as a number above 0. Convert cups, "
    "spoons, ounces, pounds and the like into grams or millilitres; a pinch or 'to taste' is a "
    "small sensible amount.";
sem DraftItem.unit = "For an ingredient: exactly 'g', 'ml' or 'piece'. Use the larder's unit when "
    "the ingredient is in the larder; otherwise g for solids and powders, ml for liquids, piece "
    "for things counted whole such as eggs, onions or lemons. For a recipe: 'servings'.";
sem DraftItem.price = "For an ingredient not in the larder, a rough typical supermarket price in "
    "US dollars for ONE unit (one gram, one millilitre, or one piece), such as 0.002 for a gram of "
    "flour or 0.30 for one egg. 0 for larder ingredients and recipes.";
sem DraftItem.allergens = "Of exactly these words, the ones the ingredient contains: gluten, "
    "dairy, egg, nuts, soy, fish. Empty when it contains none.";
sem DraftItem.note = "The line as the recipe wrote it, such as '2 cups plain flour, sifted'.";

sem DraftRecipe = "A recipe read from text the cook pasted.";
sem DraftRecipe.name = "The recipe's name, as the text gives it, or a short fitting one.";
sem DraftRecipe.servings = "How many servings the recipe makes, a whole number of 1 or more; 4 "
    "when the text does not say.";
sem DraftRecipe.steps = "The method, one step per item, in order, each a full sentence without its "
    "number.";
sem DraftRecipe.items = "Every ingredient the recipe uses, each once.";

sem Culprit = "An ingredient that brings the allergen into the recipe.";
sem Culprit.within = "The used recipe it sits in, as a path such as 'Pizza dough', or empty when "
    "the recipe uses it directly.";

sem Substitute.ingredient = "The ingredient to replace, named exactly as among the culprits.";
sem Substitute.substitute = "What to use instead, with an amount when it differs, such as 'Oat "
    "milk (same amount)'.";
sem Substitute.reason = "One short sentence: why it works and what changes in the dish.";

def read_recipe(text: str, larder: list[LarderEntry], recipes: list[str]) -> DraftRecipe by llm(
    max_output_retries=2
);

sem read_recipe = "Turn a recipe the cook pasted as plain text into a structured recipe. Match "
    "each ingredient to the cook's larder by meaning (for example 'all-purpose flour' to 'Plain "
    "flour') and use the larder's exact name and unit for it; anything not in the larder is a new "
    "ingredient. Use one of the cook's own recipes only when the text clearly calls for it by "
    "name.";
sem read_recipe.text = "The recipe as pasted: a title, ingredients and a method, in any layout.";
sem read_recipe.larder = "The ingredients the cook already keeps.";
sem read_recipe.recipes = "The names of the cook's own recipes.";

def suggest_swaps(
    recipe: str, allergen: str, culprits: list[Culprit], others: list[str]
) -> list[Substitute] by llm(max_output_retries=2);

sem suggest_swaps = "Suggest substitutes, free of the allergen, for the ingredients that bring it "
    "into the recipe: one suggestion for each culprit, practical for a home cook, that keeps the "
    "dish working.";
sem suggest_swaps.recipe = "The recipe's name.";
sem suggest_swaps.allergen = "The allergen to remove: one of gluten, dairy, egg, nuts, soy, fish.";
sem suggest_swaps.culprits = "The ingredients that contain the allergen, at any depth of the "
    "recipe.";
sem suggest_swaps.others = "The recipe's other ingredients, for context.";

def tidy_draft(draft: DraftRecipe) -> DraftRecipe;

def culprits_of(
    r: Recipe, allergen: str, within: str, scale: float, out: list[Culprit], seen: list[str]
);

def:prot parse_recipe(text: str) -> ParseResult;

def:prot save_draft(draft: DraftRecipe) -> RecipeSummary;

def:prot suggest_substitutes(recipe_id: str, allergen: str) -> SubstituteResult;
