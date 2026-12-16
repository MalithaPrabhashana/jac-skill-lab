"""The AI helpers: reading a pasted recipe into a draft to review, and suggesting substitutes for allergens.

Both ask the project's language model (`[llm]` in jac.toml, OpenAI's by default) through `by llm()`.
What the model gives is checked on the server before a page sees it: units, allergens and matches
against the cook's own larder. A failure is answered as `RemoteRejected` with a message the page shows."""

import from stdjac { ByError, Effort, RemoteRejected }

enum ItemKind {
    INGREDIENT,
    RECIPE,
}

enum Unit {
    G,
    ML,
    PIECE,
}

enum Allergen {
    GLUTEN,
    DAIRY,
    EGG,
    NUTS,
    SOY,
    FISH,
}

obj ReadItem {
    has name: str,
        kind: ItemKind,
        qty: float,
        unit: Unit,
        allergens: list[Allergen],
        price_per_unit: float;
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

def read_recipe(text: str, larder: list[str], recipes: list[str]) -> ReadRecipe by llm(
    effort=Effort.LOW, max_output_retries=2, max_tokens=8000
);

def find_swaps(
    dish: str, allergen: str, ingredients: list[str], where_used: list[str], larder: list[str]
) -> list[Swap] by llm(effort=Effort.LOW, max_output_retries=2, max_tokens=4000);

def unit_word(u: Unit) -> str;

def allergen_words(found: list[Allergen]) -> list[str];

def:prot parse_recipe(text: str) -> Draft;

def:prot save_draft(draft: Draft) -> RecipeDetail;

def:prot suggest_substitutes(recipe_id: str, allergen: str) -> list[Suggestion];

sem ItemKind.INGREDIENT = "A plain ingredient bought from a shop.";
sem ItemKind.RECIPE = "One of the cook's own recipes, named in `recipes`, used as part of this one.";
sem Unit.G = "Grams: for anything weighed, and for dry goods given in cups or spoons, converted to "
    "grams.";
sem Unit.ML = "Millilitres: for liquids, converted from cups, spoons, fl oz or litres.";
sem Unit.PIECE = "A count of whole items: eggs, onions, cloves, tins, sheets.";
sem Allergen.GLUTEN = "Wheat, barley, rye, spelt, and what is made of them: flour, bread, pasta, "
    "pastry.";
sem Allergen.DAIRY = "Milk and what is made of it: butter, cream, cheese, yoghurt.";
sem Allergen.EGG = "Eggs, and what is made with them, such as mayonnaise.";
sem Allergen.NUTS = "Tree nuts and peanuts, and what is made of them.";
sem Allergen.SOY = "Soy beans and what is made of them: soy sauce, tofu, miso.";
sem Allergen.FISH = "Fish and what is made of them, such as fish sauce or anchovies.";
sem ReadItem.name = "The ingredient's plain name, singular, with no quantity, such as 'Plain "
    "flour'. Exactly as written in `larder` or `recipes` when it is one of those.";
sem ReadItem.kind = "RECIPE only when it is one of the cook's recipes, else INGREDIENT.";
sem ReadItem.qty = "How much the recipe uses, in `unit`; for a RECIPE, in servings of it. Never "
    "zero: estimate 'a pinch' or 'to taste' as a small amount.";
sem ReadItem.unit = "The unit of `qty`. For an ingredient already in `larder`, the unit it has "
    "there. For a RECIPE, PIECE.";
sem ReadItem.allergens = "Which of the six allergens the ingredient contains. Empty for a RECIPE.";
sem ReadItem.price_per_unit = "Your estimate of a typical supermarket price, in US dollars, of ONE "
    "unit of the ingredient: one gram, one millilitre or one piece. Always above 0 for an "
    "INGREDIENT, even a rough guess: flour about 0.002 per g, milk about 0.0015 per ml, a leek "
    "about 0.8 per piece, nutmeg about 0.05 per g. 0 only for a RECIPE.";
sem ReadRecipe.name = "The dish's name, in title case.";
sem ReadRecipe.servings = "How many servings the recipe makes, as it says, else a sensible guess. "
    "At least 1.";
sem ReadRecipe.steps = "The method, one instruction per item, in order, without numbering.";
sem ReadRecipe.items = "Everything the recipe uses, each once.";
sem read_recipe = "Read a recipe a home cook pasted as plain text into its name, servings, steps "
    "and what it uses, converting every quantity into grams, millilitres or pieces.";
sem read_recipe.text = "The recipe as pasted.";
sem read_recipe.larder = "The ingredients the cook already has, each as 'name (unit)'. Use these "
    "names and units where an ingredient is one of them.";
sem read_recipe.recipes = "The names of the cook's own recipes, which this recipe may use as a "
    "part (a sauce, a dough).";
sem Swap.ingredient = "The ingredient being replaced, exactly as named in `ingredients`.";
sem Swap.substitute = "What to use in its place, with how much where it differs, in a few words.";
sem Swap.reason = "One short sentence on why it works in this dish.";
sem find_swaps = "Suggest substitutes, free of the allergen, for each ingredient that brings it "
    "into the dish: one or two for each, practical for a home cook, and free of the other five "
    "allergens where that is possible.";
sem find_swaps.dish = "The dish being cooked.";
sem find_swaps.allergen = "The allergen to avoid.";
sem find_swaps.ingredients = "The ingredients that bring the allergen in.";
sem find_swaps.where_used = "For each ingredient, which part of the dish it is in, such as "
    "'Butter: in Shortcrust pastry, inside Quiche'. Make each reason fit that use.";
sem find_swaps.larder = "What the cook already has, to prefer where it suits.";
