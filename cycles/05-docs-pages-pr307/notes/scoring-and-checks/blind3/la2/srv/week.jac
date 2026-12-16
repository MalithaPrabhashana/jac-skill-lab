"""The week plan: recipes put on days with a number of servings, and the shopping list the week needs."""

node Week {}

node Slot {
    has day: int,
        servings: float;
}

edge Holds: Week --> Slot {}

edge Cooks: Slot --> Recipe {}

def my_week -> Week;

def planned -> list[Slot];

def:prot week_plan -> list[SlotView];

def:prot plan_meal(day: int, recipe_id: str, servings: float) -> Outcome;

def:prot unplan(slot_id: str) -> Outcome;

def:prot clear_week -> Outcome;

def:prot shopping_list -> ShoppingList;
