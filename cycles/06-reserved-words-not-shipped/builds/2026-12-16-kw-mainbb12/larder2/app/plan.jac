"""The week plan: recipes put on days with a number of servings, and the shopping list they add up to."""

import from stdjac { RemoteRejected }

def my_entries -> list[PlanEntry];

def recipe_of(p: PlanEntry) -> Recipe | None;

def entry_view(p: PlanEntry, r: Recipe) -> PlanEntryView;

def expand(
    r: Recipe, servings: float, dish: str, totals: dict[str, float], dishes: dict[str, list[str]]
);

def:prot get_plan -> list[PlanEntryView];

def:prot add_to_plan(day: str, recipe_id: str, servings: int) -> list[PlanEntryView];

def:prot set_plan_servings(entry_id: str, servings: int) -> list[PlanEntryView];

def:prot remove_from_plan(entry_id: str) -> list[PlanEntryView];

def:prot clear_plan -> list[PlanEntryView];

def:prot shopping_list -> ShoppingList;
