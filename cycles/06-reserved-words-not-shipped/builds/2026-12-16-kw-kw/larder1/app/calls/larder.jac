"""The larder's endpoints: a signed-in caller lists, saves and removes their own ingredients."""

def:prot list_ingredients -> list[IngredientView];

def:prot save_ingredient(form: IngredientForm) -> IngredientView;

def:prot delete_ingredient(id: str) -> list[IngredientView];
