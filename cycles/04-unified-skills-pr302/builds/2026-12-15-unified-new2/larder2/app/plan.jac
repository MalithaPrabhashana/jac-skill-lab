"""The week plan and its shopping list: recipes put on days with servings, expanded down to ingredients."""

import from stdjac { remove }

def find_entry(id: str) -> PlanEntry | None;

def planned_recipe(p: PlanEntry) -> Recipe | None;

def expand(r: Recipe, factor: float, dish: str, into: dict[str, ShoppingItem], visiting: set[str]);

def:prot week_plan -> list[PlanEntryView];

def:prot add_to_plan(day: str, recipe_id: str, servings: float) -> Outcome;

def:prot update_plan_entry(id: str, servings: float) -> Outcome;

def:prot remove_from_plan(id: str) -> Outcome;

def:prot clear_plan -> Outcome;

def:prot shopping_list -> ShoppingList;
