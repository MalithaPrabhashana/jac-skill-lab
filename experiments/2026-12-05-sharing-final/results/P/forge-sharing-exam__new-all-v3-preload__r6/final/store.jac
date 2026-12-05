node Recipe {
    has title: str;
    has ingredients: str;
    has instructions: str;
    has owner: str;
    has sharedWith: list[str] = [];
}

def:pub add_recipe(username: str, title: str, ingredients: str, instructions: str) -> Recipe | None {
    if not title.strip() or not ingredients.strip() or not instructions.strip() {
        return None;
    }
    recipe = root ++> Recipe(
        title=title.strip(),
        ingredients=ingredients.strip(),
        instructions=instructions.strip(),
        owner=username
    );
    return recipe;
}

def:pub list_my_recipes(username: str) -> list[Recipe] {
    recipes: list[Recipe] = [];
    for r in [root -->][?:Recipe] {
        if r.owner == username {
            recipes.append(r);
        }
    }
    return recipes;
}

def:pub get_shared_recipes(username: str) -> list[Recipe] {
    recipes: list[Recipe] = [];
    for r in [root -->][?:Recipe] {
        if username in r.sharedWith {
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

def:pub share_recipe(recipe_id: str, username: str, recipient: str) -> bool {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id {
            if r.owner != username {
                return False;
            }
            if recipient not in r.sharedWith {
                r.sharedWith.append(recipient);
            }
            return True;
        }
    }
    return False;
}

def:pub unshare_recipe(recipe_id: str, username: str, recipient: str) -> bool {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id {
            if r.owner != username {
                return False;
            }
            if recipient in r.sharedWith {
                r.sharedWith.remove(recipient);
            }
            return True;
        }
    }
    return False;
}

def:pub delete_recipe(recipe_id: str, username: str) -> bool {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id {
            if r.owner != username {
                return False;
            }
            del r;
            return True;
        }
    }
    return False;
}
