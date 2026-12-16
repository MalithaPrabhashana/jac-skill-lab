"""The AI helpers: a pasted recipe read into a draft the user reviews, and substitutes for an allergen's ingredients."""

import from stdjac { ByError, Effort, RemoteRejected }

obj LarderEntry {
    has name: str,
        unit: str;
}

obj ReadItem {
    has name: str,
        quantity: float,
        unit: str,
        larder_match: str,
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

obj SwapIdea {
    has ingredient: str,
        substitute: str,
        reason: str;
}

sem LarderEntry = "An ingredient the cook already keeps, and the unit its quantities are counted "
    "in.";
sem ReadItem.name = "The ingredient's plain name, without quantities or preparation: 'Plain "
    "flour', 'Egg', 'Whole milk'.";
sem ReadItem.quantity = "How much the recipe uses, counted in this item's unit. Convert cups, "
    "spoons, ounces, pounds and the like to grams or millilitres.";
sem ReadItem.unit = "Exactly one of 'g', 'ml' or 'piece'. When larder_match names a larder "
    "ingredient, it must be that ingredient's unit.";
sem ReadItem.larder_match = "The exact name of the larder ingredient this is, when it is clearly "
    "the same thing; otherwise an empty string.";
sem ReadItem.price_per_unit = "For an ingredient not in the larder, a rough typical supermarket "
    "price in US dollars for one unit (one gram, one millilitre or one piece); 0 for one that "
    "matches the larder.";
sem ReadItem.allergens = "Which of these the ingredient contains: gluten, dairy, egg, nuts, soy, "
    "fish. Lowercase, only from that list; empty if none.";
sem ReadItem.note = "Anything the cook should check, such as a quantity the recipe left vague ('to "
    "taste' was read as 1 g); otherwise an empty string.";
sem ReadRecipe.is_recipe = "False when the text is not a recipe at all.";
sem ReadRecipe.name = "The dish's name, short and in title case.";
sem ReadRecipe.servings = "How many servings the recipe makes; a sensible guess if it doesn't say.";
sem ReadRecipe.steps = "The method, one instruction per step, in order, without numbering.";
sem ReadRecipe.items = "Every ingredient the recipe lists, once each.";
sem SwapIdea.ingredient = "The ingredient being replaced, named exactly as given.";
sem SwapIdea.substitute = "What to use instead, as a short name of at most eight words, with a "
    "ratio when it matters: 'Gluten-free flour blend (1:1)'.";
sem SwapIdea.reason = "One short sentence: why it works in this dish and how it changes the result.";

def read_recipe(text: str, larder: list[LarderEntry]) -> ReadRecipe by llm(
    effort=Effort.LOW, max_tokens=12000, max_output_retries=2
);

sem read_recipe = "Read a recipe a home cook pasted into a structured recipe. Match each "
    "ingredient to the cook's larder where it is clearly the same thing, and convert quantities to "
    "that ingredient's unit.";
sem read_recipe.text = "The recipe as pasted: a title, ingredients with quantities, and a method, "
    "in any layout.";
sem read_recipe.larder = "The ingredients the cook already has, with their units.";

def suggest_swaps(
    dish: str, allergen: str, culprits: list[str], everything: list[str]
) -> list[SwapIdea] by llm(effort=Effort.LOW, max_tokens=8000, max_output_retries=2);

sem suggest_swaps = "Suggest substitutes, free of the allergen, for the ingredients of a dish that "
    "bring the allergen in. Give one or two practical suggestions for each such ingredient, suited "
    "to the dish. Prefer substitutes free of every common allergen (gluten, dairy, egg, nuts, soy, "
    "fish); when one does contain another, say which in its reason.";
sem suggest_swaps.dish = "The dish's name.";
sem suggest_swaps.allergen = "The allergen to avoid.";
sem suggest_swaps.culprits = "The ingredients that bring the allergen in, which need substitutes.";
sem suggest_swaps.everything = "Every ingredient the dish uses, for context.";

def ai_failure(e: Exception) -> str;

def known_allergens(given: list[str]) -> list[str];

def draft_of(read: ReadRecipe) -> RecipeDraft;

def read_pasted_text(text: str) -> DraftResult;

def save_draft_now(draft: RecipeDraft) -> Recipe;

def substitutes_for(r: Recipe, allergen: str) -> SubstituteResult;
