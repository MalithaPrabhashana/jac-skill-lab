node Recipe {
    has title: str,
        ingredients: str,
        instructions: str,
        owner_username: str,
        shared_with: list[str] = [];
}

def:pub add_recipe(username: str, title: str, ingredients: str, instructions: str) -> Recipe | None {
    if not title.strip() or not ingredients.strip() or not instructions.strip() {
        return None;
    }
    r = Recipe(
        title=title.strip(),
        ingredients=ingredients.strip(),
        instructions=instructions.strip(),
        owner_username=username,
        shared_with=[]
    );
    root ++> r;
    return r;
}

def:pub list_recipes_for_user(username: str) -> list[Recipe] {
    all_recipes = [root -->][?:Recipe];
    result = [];
    for r in all_recipes {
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

def:pub delete_recipe(recipe_id: str, username: str) -> bool {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id {
            if r.owner_username != username {
                return False;
            }
            del r;
            return True;
        }
    }
    return False;
}

def:pub share_recipe(recipe_id: str, owner_username: str, share_with_username: str) -> bool {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id {
            if r.owner_username != owner_username {
                return False;
            }
            if share_with_username not in r.shared_with {
                r.shared_with.append(share_with_username);
            }
            return True;
        }
    }
    return False;
}

def:pub unshare_recipe(recipe_id: str, owner_username: str, share_with_username: str) -> bool {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id {
            if r.owner_username != owner_username {
                return False;
            }
            if share_with_username in r.shared_with {
                r.shared_with.remove(share_with_username);
            }
            return True;
        }
    }
    return False;
}
