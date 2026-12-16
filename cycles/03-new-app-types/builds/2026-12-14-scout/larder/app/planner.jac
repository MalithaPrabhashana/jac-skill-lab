"""The week plan and its shopping list: recipes on days with servings, and every ingredient the week needs, added up."""

import from stdjac { remove }

def day_node(called: str) -> Day;
def find_entry(id: str) -> PlanItem | None;
def:prot get_plan -> list[PlanDay];
def:prot plan_recipe(day: str, recipe_id: str, servings: float) -> Outcome;
def:prot change_servings(entry_id: str, servings: float) -> Outcome;
def:prot unplan(entry_id: str) -> Outcome;
def:prot clear_plan -> Outcome;
def:prot shopping_list -> ShoppingList;
