"""The week server: recipes put on days with a number of servings, and the shopping list the week needs."""

import from stdjac { remove }

glob DAYS: list[str] = [
    "Monday",
    "Tuesday",
    "Wednesday",
    "Thursday",
    "Friday",
    "Saturday",
    "Sunday",
];

def recipe_of(p: PlanEntry) -> Recipe | None;

def:prot week_plan -> list[PlanEntryView];

def:prot plan_meal(day: int, recipe_id: str, servings: float) -> Outcome;

def:prot update_meal(entry_id: str, servings: float) -> Outcome;

def:prot remove_meal(entry_id: str) -> Outcome;

def:prot clear_week -> Outcome;

def:prot shopping_list -> ShoppingList;
