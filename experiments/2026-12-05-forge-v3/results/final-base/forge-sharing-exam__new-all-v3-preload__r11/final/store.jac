node Recipe {
    has title: str,
        ingredients: str,
        instructions: str,
        owner: str,
        shared_with: list[str] = [];
}

def:protect add_recipe(title: str, ingredients: str, instructions: str) -> Recipe | None {
    if not title.strip() or not ingredients.strip() or not instructions.strip() {
        return None;
    }
    recipe = root ++> Recipe(
        title=title.strip(),
        ingredients=ingredients.strip(),
        instructions=instructions.strip(),
        owner="current_user"
    );
    return recipe;
}

def:protect list_my_recipes -> list[Recipe] {
    return [root -->][?:Recipe];
}

def:protect delete_recipe(recipe_id: str) -> bool {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id {
            del r;
            return True;
        }
    }
    return False;
}

def:protect get_recipe(recipe_id: str) -> Recipe | None {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id {
            return r;
        }
    }
    return None;
}

def:protect share_recipe(recipe_id: str, recipient_username: str) -> bool {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id {
            if recipient_username not in r.shared_with {
                r.shared_with.append(recipient_username);
                return True;
            }
            return False;
        }
    }
    return False;
}

def:protect unshare_recipe(recipe_id: str, recipient_username: str) -> bool {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id {
            if recipient_username in r.shared_with {
                r.shared_with.remove(recipient_username);
                return True;
            }
            return False;
        }
    }
    return False;
}
