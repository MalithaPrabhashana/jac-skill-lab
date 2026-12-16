"""The caller's week plan: recipes on days with a number of servings, and the shopping list the week needs."""

import from stdjac { remove }

def find_plan_item(id: str) -> PlanItem | None;

def plan_recipe(p: PlanItem) -> Recipe | None;

def:prot list_plan -> list[PlanEntry];

def:prot add_to_plan(day: int, recipe_id: str, servings: float) -> Outcome;

def:prot set_plan_servings(id: str, servings: float) -> Outcome;

def:prot remove_from_plan(id: str) -> Outcome;

def:prot clear_plan -> Outcome;

def:prot shopping_list -> ShoppingList;
