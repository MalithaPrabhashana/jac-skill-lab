node Recipe {
    has title: str,
        ingredients: list[str],
        instructions: str,
        owner_username: str,
        shared_with: list[str] = [];
}

def:pub add_recipe(title: str, ingredients: list[str], instructions: str, owner_username: str) -> str {
    if not title.strip() or not instructions.strip() or len(ingredients) == 0 { return ""; }
    r = root ++> Recipe(
        title=title.strip(),
        ingredients=ingredients,
        instructions=instructions.strip(),
        owner_username=owner_username,
        shared_with=[]
    );
    return jid(r);
}

def:pub get_recipes(username: str) -> list[Recipe] {
    result: list[Recipe] = [];
    for r in [root -->][?:Recipe] {
        if r.owner_username == username or username in r.shared_with {
            result.append(r);
        }
    }
    return result;
}

def:pub get_recipe(recipe_id: str) -> Recipe | None {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id {
            return r;
        }
    }
    return None;
}

def:pub update_recipe(recipe_id: str, owner_username: str, title: str, ingredients: list[str], instructions: str) -> bool {
    if not title.strip() or not instructions.strip() or len(ingredients) == 0 { return False; }
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id and r.owner_username == owner_username {
            r.title = title.strip();
            r.ingredients = ingredients;
            r.instructions = instructions.strip();
            return True;
        }
    }
    return False;
}

def:pub delete_recipe(recipe_id: str, owner_username: str) -> bool {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id and r.owner_username == owner_username {
            del r;
            return True;
        }
    }
    return False;
}

def:pub share_recipe(recipe_id: str, owner_username: str, recipient_username: str) -> bool {
    if owner_username == recipient_username { return False; }
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id and r.owner_username == owner_username {
            if recipient_username not in r.shared_with {
                r.shared_with.append(recipient_username);
                return True;
            }
            return False;
        }
    }
    return False;
}

def:pub unshare_recipe(recipe_id: str, owner_username: str, recipient_username: str) -> bool {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id and r.owner_username == owner_username {
            if recipient_username in r.shared_with {
                r.shared_with.remove(recipient_username);
                return True;
            }
            return False;
        }
    }
    return False;
}

def:pub can_view_recipe(recipe_id: str, username: str) -> bool {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id {
            return r.owner_username == username or username in r.shared_with;
        }
    }
    return False;
}

def:pub can_edit_recipe(recipe_id: str, username: str) -> bool {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id {
            return r.owner_username == username;
        }
    }
    return False;
}
