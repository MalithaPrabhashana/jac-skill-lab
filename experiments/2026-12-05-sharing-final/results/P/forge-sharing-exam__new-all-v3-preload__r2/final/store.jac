node Recipe {
    has title: str,
        ingredients: str,
        instructions: str,
        sharedWith: list[str] = [];
}

def:pub add_recipe(title: str, ingredients: str, instructions: str) -> Recipe | None {
    if not title.strip() or not ingredients.strip() or not instructions.strip() {
        return None;
    }
    return root ++> Recipe(title=title.strip(), ingredients=ingredients.strip(), instructions=instructions.strip());
}

def:pub get_recipes -> list[Recipe] {
    return [root -->][?:Recipe];
}

def:pub share_recipe(recipe_id: str, username: str) -> bool {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id and username not in r.sharedWith {
            r.sharedWith.append(username);
            return True;
        }
    }
    return False;
}

def:pub unshare_recipe(recipe_id: str, username: str) -> bool {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id and username in r.sharedWith {
            r.sharedWith.remove(username);
            return True;
        }
    }
    return False;
}

def:pub delete_recipe(recipe_id: str) -> bool {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id {
            del r;
            return True;
        }
    }
    return False;
}
