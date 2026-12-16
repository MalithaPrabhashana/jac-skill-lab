"""The week plan: recipes put on days with a number of servings, and the shopping list the week needs."""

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

node PlanEntry {
    has day: str,
        servings: float = 1.0;
}

edge Planned: PlanEntry --> Recipe {}

def my_entries -> list[PlanEntry];

def recipe_of(p: PlanEntry) -> Recipe | None;

def gather(r: Recipe, servings: float, totals: dict[str, float], seen: dict[str, Ingredient]);

def:prot list_plan -> list[PlanItem];

def:prot add_to_plan(day: str, recipe_id: str, servings: float) -> Saved;

def:prot set_plan_servings(id: str, servings: float) -> Saved;

def:prot remove_from_plan(id: str) -> Saved;

def:prot clear_plan -> Saved;

def:prot shopping_list -> Shopping;
