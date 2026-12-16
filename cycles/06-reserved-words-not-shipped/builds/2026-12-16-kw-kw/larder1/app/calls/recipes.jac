"""The recipes' endpoints: a signed-in caller's recipes, what each uses, and the details worked out from them."""

def:prot list_recipes -> list[RecipeCard];

def:prot create_recipe(form: RecipeForm) -> RecipeCard;

def:prot recipe_detail(id: str) -> RecipeDetail;

def:prot update_recipe(form: RecipeForm) -> RecipeDetail;

def:prot delete_recipe(id: str) -> list[RecipeCard];

def:prot set_use(recipe_id: str, kind: str, target_id: str, qty: float) -> RecipeDetail;

def:prot remove_use(recipe_id: str, kind: str, target_id: str) -> RecipeDetail;

def:prot use_options(recipe_id: str) -> UseOptions;
