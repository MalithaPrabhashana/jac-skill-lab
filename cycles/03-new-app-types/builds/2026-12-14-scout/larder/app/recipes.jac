"""The recipe endpoints: each cook's recipes, what they use, their cost, allergens, and where they are used."""

import from stdjac { remove }

def summary_of(r: Recipe) -> RecipeSummary;
def detail_of(r: Recipe) -> RecipeDetail;
def loop_text(path: list[Recipe]) -> str;
def:prot list_recipes -> list[RecipeSummary];
def:prot get_recipe(id: str) -> RecipeDetail | None;
def:prot save_recipe(id: str, name: str, servings: int, steps: list[str]) -> Outcome;
def:prot delete_recipe(id: str) -> Outcome;
def:prot add_use(recipe_id: str, kind: str, target_id: str, qty: float) -> Outcome;
def:prot remove_use(recipe_id: str, kind: str, target_id: str) -> Outcome;
