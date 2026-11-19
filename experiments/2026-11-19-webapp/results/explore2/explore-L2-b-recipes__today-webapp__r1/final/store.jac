"""Recipe book - Server-Side Data Layer.

Recipes are stored as `Recipe` nodes on the graph and persist across
restarts. There is no login, so every endpoint is `:pub`: `root` is the
shared guest graph and every visitor reads and writes the same recipes.
"""

node Recipe {
    has title: str = "",
        ingredients: list[str] = [],
        steps: str = "";
}

def:pub list_recipes -> list[Recipe] {
    return [root -->][?:Recipe];
}

def:pub get_recipe(id: str) -> Recipe | None {
    target = jobj(id);
    if isinstance(target, Recipe) {
        return target;
    }
    return None;
}

def:pub create_recipe(title: str, ingredients: list[str], steps: str) -> Recipe {
    return root ++> Recipe(title=title, ingredients=ingredients, steps=steps);
}
