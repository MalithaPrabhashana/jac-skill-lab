"""The week's plan and its shopping list: recipes on days, expanded down to every ingredient and added up."""

import from stdjac { remove }

def planned_recipe(p: PlanEntry) -> Recipe | None;

def find_entry(id: str) -> PlanEntry | None;

def expand(
    r: Recipe, batches: float, need: dict[str, float], dish: str, used_by: dict[str, list[str]]
);

def check_servings(servings: float) -> str;

def:prot list_plan -> list[PlanItem];

def:prot add_to_plan(day: int, recipe_id: str, servings: float) -> Outcome;

def:prot set_plan_servings(id: str, servings: float) -> Outcome;

def:prot remove_from_plan(id: str) -> Outcome;

def:prot clear_plan -> Outcome;

def:prot shopping_list -> ShoppingList;
