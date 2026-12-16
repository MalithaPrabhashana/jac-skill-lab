"""What the server and the pages both speak: the larder's fixed lists and the views of ingredients, recipes and plans."""

glob ALLERGENS: list[str] = ["gluten", "dairy", "egg", "nuts", "soy", "fish"],
     UNITS: list[str] = ["g", "ml", "piece"],
     DAYS: list[str] = [
         "Monday",
         "Tuesday",
         "Wednesday",
         "Thursday",
         "Friday",
         "Saturday",
         "Sunday",
     ];

def money(amount: float) -> str;

def amount(value: float) -> str;

def unit_price(price: float, unit: str) -> str;

def bulk_price(price: float, unit: str) -> str;

obj Outcome {
    has ok: bool,
        message: str = "",
        id: str = "";
}

obj IngredientInfo {
    has id: str,
        name: str,
        unit: str,
        price: float,
        allergens: list[str],
        used_by: list[str] = [];
}

obj RecipeCard {
    has id: str,
        name: str,
        servings: int,
        cost_per_serving: float,
        allergens: list[str],
        uses: int = 0;
}

obj UseLine {
    has id: str,
        kind: str,
        target_id: str,
        name: str,
        qty: float,
        unit: str,
        cost: float,
        allergens: list[str] = [];
}

obj AllergenTrail {
    has allergen: str,
        ingredients: list[str] = [],
        via: list[str] = [],
        paths: list[str] = [];
}

obj RecipeLink {
    has id: str,
        name: str,
        direct: bool = True;
}

obj RecipeDetail {
    has id: str,
        name: str,
        servings: int,
        steps: list[str],
        uses: list[UseLine],
        batch_cost: float,
        cost_per_serving: float,
        allergens: list[AllergenTrail],
        used_in: list[RecipeLink] = [];
}

obj DraftItem {
    has kind: str,
        name: str,
        quantity: float,
        unit: str,
        ref_id: str = "",
        allergens: list[str] = [],
        price: float = 0.0,
        note: str = "";
}

obj Draft {
    has name: str,
        servings: int,
        steps: list[str],
        items: list[DraftItem];
}

obj DraftResult {
    has ok: bool,
        error: str = "",
        draft: Draft | None = None;
}

obj Swap {
    has replaces: str,
        suggestion: str,
        reason: str;
}

sem Swap = "One substitute for one ingredient that brings the allergen in.";
sem Swap.replaces = "The ingredient being replaced, named exactly as it was given.";
sem Swap.suggestion = "The substitute, with how much to use if that differs, e.g. 'Olive oil (use "
    "40 ml)'. It must not contain the allergen.";
sem Swap.reason = "One short sentence on why it works in this dish.";

obj SwapResult {
    has ok: bool,
        error: str = "",
        culprits: list[str] = [],
        swaps: list[Swap] = [];
}

def measure(qty: float, unit: str) -> str;

obj PlanEntry {
    has id: str,
        day: int,
        recipe_id: str,
        recipe_name: str,
        servings: float,
        cost: float,
        allergens: list[str] = [];
}

obj ShopLine {
    has id: str,
        name: str,
        qty: float,
        unit: str,
        cost: float,
        priced: bool,
        dishes: list[str] = [];
}

obj ShoppingList {
    has lines: list[ShopLine],
        total: float,
        unpriced: int = 0,
        dishes: int = 0;
}
