node Recipe {
    has title: str;
    has ingredients: str;
    has instructions: str;
    has owner: str;
    has shared_with: list[str] = [];
}

def:protect add_recipe(title: str, ingredients: str, instructions: str, username: str) -> Recipe | None {
    if not title.strip() { return None; }
    recipe = Recipe(
        title=title.strip(),
        ingredients=ingredients.strip(),
        instructions=instructions.strip(),
        owner=username
    );
    root ++> recipe;
    return recipe;
}

def:protect list_recipes(username: str) -> list[Recipe] {
    all_recipes: list[Recipe] = [root -->][?:Recipe];
    mine: list[Recipe] = [r for r in all_recipes if r.owner == username];
    shared: list[Recipe] = [r for r in all_recipes if username in r.shared_with];
    result: list[Recipe] = mine;
    result.extend(shared);
    return result;
}

def:protect get_recipe(recipe_id: str, username: str) -> Recipe | None {
    for recipe in [root -->][?:Recipe] {
        if jid(recipe) == recipe_id {
            if recipe.owner == username or username in recipe.shared_with {
                return recipe;
            }
        }
    }
    return None;
}

def:protect share_recipe(recipe_id: str, with_username: str, current_username: str) -> bool {
    for recipe in [root -->][?:Recipe] {
        if jid(recipe) == recipe_id {
            if recipe.owner != current_username { return False; }
            if with_username not in recipe.shared_with {
                recipe.shared_with.append(with_username);
            }
            return True;
        }
    }
    return False;
}

def:protect unshare_recipe(recipe_id: str, from_username: str, current_username: str) -> bool {
    for recipe in [root -->][?:Recipe] {
        if jid(recipe) == recipe_id {
            if recipe.owner != current_username { return False; }
            if from_username in recipe.shared_with {
                recipe.shared_with.remove(from_username);
            }
            return True;
        }
    }
    return False;
}

def:protect delete_recipe(recipe_id: str, current_username: str) -> bool {
    for recipe in [root -->][?:Recipe] {
        if jid(recipe) == recipe_id {
            if recipe.owner != current_username { return False; }
            del recipe;
            return True;
        }
    }
    return False;
}
