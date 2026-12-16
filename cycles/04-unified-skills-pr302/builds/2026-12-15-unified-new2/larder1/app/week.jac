"""The week's plan: recipes put on days with a number of servings, and the shopping list it adds up to."""

import from stdjac { RemoteRejected }

def plan_items -> list[PlanItem];

def find_plan_item(id: str) -> PlanItem;

def clean_plan_servings(servings: float) -> float;

def plan_view -> list[PlanEntry];

def expand(
    r: Recipe,
    batches: float,
    need: dict[str, float],
    found: dict[str, Ingredient],
    users: dict[str, list[str]],
    dish: str,
);

def:prot list_plan -> list[PlanEntry];

def:prot add_to_plan(day: str, recipe_id: str, servings: float) -> list[PlanEntry];

def:prot change_plan_servings(id: str, servings: float) -> list[PlanEntry];

def:prot remove_from_plan(id: str) -> list[PlanEntry];

def:prot clear_plan -> list[PlanEntry];

def:prot shopping_list -> ShoppingList;
