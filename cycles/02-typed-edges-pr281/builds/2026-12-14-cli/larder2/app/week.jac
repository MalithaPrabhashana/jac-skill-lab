"""The week: recipes put on days with a number of servings, and the shopping list it needs with every recipe expanded."""

node Day {
    has index: int;
}

node Basket {
    has got: list[str] = [];
}

edge Planned: Day --> Recipe {
    has servings: float = 1.0;
}

def day_node(at: int) -> Day;

def basket -> Basket;

def find_planned(entry_id: str) -> Planned | None;

def expand(
    r: Recipe,
    servings: float,
    totals: dict[str, float],
    found: dict[str, Ingredient],
    dishes: dict[str, list[str]],
    dish: str,
);

def:prot week_plan -> Week;

def:prot plan_recipe(day: int, recipe_id: str, servings: float) -> Outcome;

def:prot set_planned(entry_id: str, servings: float) -> Outcome;

def:prot unplan(entry_id: str) -> Outcome;

def:prot clear_week -> Outcome;

def:prot shopping_list -> ShoppingList;

def:prot tick(ingredient_id: str, got: bool) -> Outcome;
