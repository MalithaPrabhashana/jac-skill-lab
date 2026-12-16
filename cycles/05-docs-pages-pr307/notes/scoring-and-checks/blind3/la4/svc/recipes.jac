"""The recipe endpoints: each user's recipes, what they use, and refusing a use that would make a recipe contain itself."""

import from stdjac { RemoteRejected }

def clean_steps(steps: list[str]) -> list[str];

def checked_recipe(name: str, servings: int, keep: str) -> str;

def summary(r: Recipe) -> RecipeSummary;

def detail(r: Recipe) -> RecipeDetail;

def:prot list_recipes -> list[RecipeSummary];

def:prot create_recipe(name: str, servings: int, steps: list[str]) -> str;

def:prot get_recipe(id: str) -> RecipeDetail;

def:prot update_recipe(id: str, name: str, servings: int, steps: list[str]) -> RecipeDetail;

def:prot delete_recipe(id: str);

def:prot add_use(id: str, target: str, qty: float) -> RecipeDetail;

def:prot change_use(id: str, use: str, qty: float) -> RecipeDetail;

def:prot remove_use(id: str, use: str) -> RecipeDetail;
