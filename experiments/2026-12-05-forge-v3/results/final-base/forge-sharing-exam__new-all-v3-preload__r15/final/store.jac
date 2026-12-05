node Recipe {
    has title: str,
        ingredients: list[str],
        instructions: str,
        owner: str,
        sharedWith: list[str] = [];
}

def:pub add_recipe(username: str, title: str, ingredients: list[str], instructions: str) -> Recipe | None {
    if not title.strip() { return None; }
    return root ++> Recipe(
        title=title.strip(),
        ingredients=ingredients,
        instructions=instructions,
        owner=username,
        sharedWith=[]
    );
}

def:pub list_recipes(username: str) -> list[Recipe] {
    all: list[Recipe] = [root -->][?:Recipe];
    return [r for r in all if r.owner == username or username in r.sharedWith];
}

def:pub get_recipe(recipe_id: str) -> Recipe | None {
    recipes: list[Recipe] = [root -->][?:Recipe];
    for r in recipes {
        if jid(r) == recipe_id { return r; }
    }
    return None;
}

def:pub delete_recipe(recipe_id: str, username: str) -> bool {
    recipes: list[Recipe] = [root -->][?:Recipe];
    for r in recipes {
        if jid(r) == recipe_id && r.owner == username {
            del r;
            return True;
        }
    }
    return False;
}

def:pub update_recipe(recipe_id: str, username: str, title: str, ingredients: list[str], instructions: str) -> Recipe | None {
    recipes: list[Recipe] = [root -->][?:Recipe];
    for r in recipes {
        if jid(r) == recipe_id && r.owner == username {
            r.title = title;
            r.ingredients = ingredients;
            r.instructions = instructions;
            return r;
        }
    }
    return None;
}

def:pub share_recipe(recipe_id: str, owner: str, share_with: str) -> bool {
    recipes: list[Recipe] = [root -->][?:Recipe];
    for r in recipes {
        if jid(r) == recipe_id && r.owner == owner {
            if share_with not in r.sharedWith {
                r.sharedWith.append(share_with);
            }
            return True;
        }
    }
    return False;
}

def:pub unshare_recipe(recipe_id: str, owner: str, unshare_with: str) -> bool {
    recipes: list[Recipe] = [root -->][?:Recipe];
    for r in recipes {
        if jid(r) == recipe_id && r.owner == owner {
            if unshare_with in r.sharedWith {
                r.sharedWith.remove(unshare_with);
            }
            return True;
        }
    }
    return False;
}

def:pub get_sharing_info(recipe_id: str) -> list[str] {
    r: Recipe | None = get_recipe(recipe_id);
    if r is None { return []; }
    return r.sharedWith;
}
