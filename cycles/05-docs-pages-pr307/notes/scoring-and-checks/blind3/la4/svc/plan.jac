"""The week plan and its shopping list: recipes put on days with servings, and every ingredient the week needs, added up."""

import from stdjac { RemoteRejected }

def week -> list[PlanDay];

def find_planned(id: str) -> PlannedUse;

def checked_servings(servings: float) -> float;

def:prot get_plan -> list[PlanDay];

def:prot plan_recipe(day: str, recipe_id: str, servings: float) -> list[PlanDay];

def:prot change_planned(id: str, servings: float) -> list[PlanDay];

def:prot unplan(id: str) -> list[PlanDay];

def:prot clear_plan -> list[PlanDay];

def:prot shopping_list -> ShoppingList;
