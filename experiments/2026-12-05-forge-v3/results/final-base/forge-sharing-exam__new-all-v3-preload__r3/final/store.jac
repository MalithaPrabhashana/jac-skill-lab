node Recipe {
    has title: str,
        ingredients: str,
        instructions: str,
        owner_username: str,
        shared_with: list[str] = [];
}

def:pub create_recipe(username: str, title: str, ingredients: str, instructions: str) -> Recipe | None {
    if not username or not title.strip() or not ingredients.strip() or not instructions.strip() {
        return None;
    }
    r = root ++> Recipe(
        title=title.strip(),
        ingredients=ingredients.strip(),
        instructions=instructions.strip(),
        owner_username=username
    );
    return r;
}

def:pub list_my_recipes(username: str) -> list[Recipe] {
    return [r for r in [root -->][?:Recipe] if r.owner_username == username];
}

def:pub list_shared_with_me(username: str) -> list[Recipe] {
    return [r for r in [root -->][?:Recipe] if username in r.shared_with];
}

def:pub get_recipe(recipe_id: str, username: str) -> Recipe | None {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id {
            if r.owner_username == username or username in r.shared_with {
                return r;
            }
        }
    }
    return None;
}

def:pub share_recipe(recipe_id: str, owner_username: str, recipient_username: str) -> bool {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id and r.owner_username == owner_username {
            if recipient_username not in r.shared_with and recipient_username != owner_username {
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

def:pub delete_recipe(recipe_id: str, username: str) -> bool {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id and r.owner_username == username {
            del r;
            return True;
        }
    }
    return False;
}
