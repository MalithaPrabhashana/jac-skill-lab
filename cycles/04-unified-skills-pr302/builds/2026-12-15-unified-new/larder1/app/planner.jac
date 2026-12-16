"""The week plan and its shopping list: recipes put on days, and every ingredient the week needs, added up and costed."""

import from stdjac { RemoteRejected }

node PlanEntry {
    has day: int,
        servings: int = 1;
}

edge Plans: PlanEntry --> Recipe {}

obj PlanItem {
    has id: str,
        recipe_id: str,
        recipe_name: str,
        servings: int,
        cost: float;
}

obj PlanDay {
    has day: int,
        name: str,
        items: list[PlanItem] = [],
        cost: float = 0.0;
}

obj WeekPlan {
    has days: list[PlanDay] = [],
        total_cost: float = 0.0,
        meals: int = 0;
}

obj ShoppingLine {
    has id: str,
        name: str,
        unit: str,
        qty: float,
        cost: float,
        allergens: list[str] = [],
        used_for: list[str] = [];
}

obj ShoppingList {
    has lines: list[ShoppingLine] = [],
        total_cost: float = 0.0,
        meals: int = 0;
}

obj Overview {
    has ingredients: int = 0,
        recipes: int = 0,
        meals: int = 0,
        week_cost: float = 0.0;
}

def own_entry(id: str) -> PlanEntry;

def checked_day(day: int) -> int;

def planned -> list[PlanEntry];

def expand(
    r: Recipe,
    servings: float,
    dish: str,
    need: dict[str, float],
    found: dict[str, Ingredient],
    used: dict[str, list[str]],
);

def:prot week_plan -> WeekPlan;

def:prot add_to_plan(day: int, recipe_id: str, servings: int) -> WeekPlan;

def:prot change_plan_entry(id: str, day: int, servings: int) -> WeekPlan;

def:prot remove_from_plan(id: str) -> WeekPlan;

def:prot clear_plan -> WeekPlan;

def:prot shopping_list -> ShoppingList;

def:prot overview -> Overview;
