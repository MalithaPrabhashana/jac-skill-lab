"""The week plan: which recipe each user cooks on which day and for how many, and the shopping list it adds up to."""

import from stdjac { RemoteRejected, remove }

node Meal {
    has day: str,
        servings: float;
}

edge Cooks: Meal --> Recipe {}

def meals -> list[Meal];

def find_meal(id: str) -> Meal;

def plan_view -> PlanView;

def:prot get_plan -> PlanView;

def:prot plan_meal(day: str, recipe_id: str, servings: float) -> PlanView;

def:prot change_meal(id: str, servings: float) -> PlanView;

def:prot drop_meal(id: str) -> PlanView;

def:prot clear_plan -> PlanView;

def:prot shopping_list -> ShoppingList;
