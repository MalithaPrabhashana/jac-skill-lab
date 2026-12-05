node Recipe {
    has title: str,
        ingredients: str,
        instructions: str,
        owner: str;
    has shared_with: list[str] = [];
}

def:protect add_recipe(title: str, ingredients: str, instructions: str, owner: str) -> Recipe | None {
    if not title.strip() { return None; }
    return root ++> Recipe(
        title=title.strip(),
        ingredients=ingredients.strip(),
        instructions=instructions.strip(),
        owner=owner
    );
}

def:protect list_recipes(username: str) -> list[Recipe] {
    all_recipes = [root -->][?:Recipe];
    return [r for r in all_recipes if r.owner == username or username in r.shared_with];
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

def:protect delete_recipe(recipe_id: str, owner: str) -> bool {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id and r.owner == owner {
            del r;
            return True;
        }
    }
    return False;
}

def:protect share_recipe(recipe_id: str, owner: str, recipient: str) -> bool {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id and r.owner == owner {
            if recipient not in r.shared_with {
                r.shared_with.append(recipient);
                return True;
            }
            return False;
        }
    }
    return False;
}

def:protect unshare_recipe(recipe_id: str, owner: str, recipient: str) -> bool {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id and r.owner == owner {
            if recipient in r.shared_with {
                r.shared_with.remove(recipient);
                return True;
            }
            return False;
        }
    }
    return False;
}
