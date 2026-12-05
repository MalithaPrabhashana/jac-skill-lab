node Recipe {
    has title: str,
        ingredients: list[str],
        instructions: str,
        owner: str,
        shared_with: list[str] = [];
}

def:pub add_recipe(username: str, title: str, ingredients: list[str], instructions: str) -> Recipe | None {
    if not title.strip() or not username.strip() { return None; }
    recipe = Recipe(title=title.strip(), ingredients=ingredients, instructions=instructions, owner=username);
    return root ++> recipe;
}

def:pub list_recipes(username: str) -> list[Recipe] {
    recipes: list[Recipe] = [];
    for r in [root -->][?:Recipe] {
        if r.owner == username or username in r.shared_with {
            recipes.append(r);
        }
    }
    return recipes;
}

def:pub get_recipe(recipe_id: str) -> Recipe | None {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id {
            return r;
        }
    }
    return None;
}

def:pub share_recipe(recipe_id: str, with_username: str, owner: str) -> bool {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id and r.owner == owner {
            if with_username not in r.shared_with {
                r.shared_with.append(with_username);
            }
            return True;
        }
    }
    return False;
}

def:pub unshare_recipe(recipe_id: str, with_username: str, owner: str) -> bool {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id and r.owner == owner {
            if with_username in r.shared_with {
                r.shared_with.remove(with_username);
            }
            return True;
        }
    }
    return False;
}

def:pub delete_recipe(recipe_id: str, owner: str) -> bool {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id and r.owner == owner {
            del r;
            return True;
        }
    }
    return False;
}
