node Recipe {
    has title: str;
    has ingredients: str;
    has instructions: str;
    has owner: str;
    has shared_with: list[str] = [];
}

def:protect add_recipe(username: str, title: str, ingredients: str, instructions: str) -> Recipe | None {
    if not title.strip() or not ingredients.strip() or not instructions.strip() {
        return None;
    }
    return root ++> Recipe(
        title=title.strip(),
        ingredients=ingredients.strip(),
        instructions=instructions.strip(),
        owner=username,
        shared_with=[]
    );
}

def:protect list_my_recipes(username: str) -> list[Recipe] {
    return [r for r in [root -->][?:Recipe] if r.owner == username];
}

def:protect list_shared_recipes(username: str) -> list[Recipe] {
    return [r for r in [root -->][?:Recipe] if username in r.shared_with];
}

def:protect get_recipe(recipe_id: str, username: str) -> Recipe | None {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id {
            if r.owner == username or username in r.shared_with {
                return r;
            }
        }
    }
    return None;
}

def:protect update_recipe(recipe_id: str, username: str, title: str, ingredients: str, instructions: str) -> Recipe | None {
    if not title.strip() or not ingredients.strip() or not instructions.strip() {
        return None;
    }
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id and r.owner == username {
            r.title = title.strip();
            r.ingredients = ingredients.strip();
            r.instructions = instructions.strip();
            return r;
        }
    }
    return None;
}

def:protect delete_recipe(recipe_id: str, username: str) -> bool {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id and r.owner == username {
            del r;
            return True;
        }
    }
    return False;
}

def:protect share_recipe(recipe_id: str, username: str, share_with: str) -> bool {
    if username == share_with {
        return False;
    }
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id and r.owner == username {
            if share_with not in r.shared_with {
                r.shared_with.append(share_with);
            }
            return True;
        }
    }
    return False;
}

def:protect unshare_recipe(recipe_id: str, username: str, unshare_with: str) -> bool {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id and r.owner == username {
            if unshare_with in r.shared_with {
                r.shared_with.remove(unshare_with);
            }
            return True;
        }
    }
    return False;
}
