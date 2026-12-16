"""The week's endpoints: recipes put on days with servings, and the shopping list that expands and adds them up."""

import from stdjac { remove }

def find_entry(id: str) -> PlanEntry | None;

def entry_recipe(p: PlanEntry) -> Recipe | None;

def:prot list_plan -> list[PlanItem];

def:prot add_to_plan(day: str, recipe_id: str, servings: float) -> Outcome;

def:prot set_plan_servings(id: str, servings: float) -> Outcome;

def:prot remove_from_plan(id: str) -> Outcome;

def:prot clear_plan -> Outcome;

def:prot shopping_list -> ShoppingList;
