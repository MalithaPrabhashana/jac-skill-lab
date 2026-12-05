node Profile {
    has username: str;
}

node Recipe {
    has title: str,
        ingredients: str,
        instructions: str,
        shared_with: list[str] = [];
}

def:protect ensure_profile(username: str) -> None {
    if len([root -->][?:Profile]) > 0 { return; }
    root ++> Profile(username=username.strip());
}

def:protect add_recipe(title: str, ingredients: str, instructions: str) -> Recipe {
    return root ++> Recipe(
        title=title.strip(),
        ingredients=ingredients.strip(),
        instructions=instructions.strip()
    );
}

def:protect list_recipes -> list[Recipe] {
    return [root -->][?:Recipe];
}

def:protect get_recipe(recipe_id: str) -> Recipe | None {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id { return r; }
    }
    return None;
}

def:protect remove_recipe(recipe_id: str) -> bool {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id {
            del r;
            return True;
        }
    }
    return False;
}

def find_root_by_username(username: str) -> Root | None {
    for r in allroots() {
        for p in [r -->][?:Profile] {
            if p.username == username { return r; }
        }
    }
    return None;
}

def:protect share_recipe(recipe_id: str, username: str) -> bool {
    recipe: Recipe | None = None;
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id {
            recipe = r;
            break;
        }
    }
    if recipe is None { return False; }

    target = find_root_by_username(username.strip());
    if target is None or jid(target) == jid(root) { return False; }

    if username.strip() not in recipe.shared_with {
        recipe.shared_with.append(username.strip());
    }
    return True;
}

def:protect unshare_recipe(recipe_id: str, username: str) -> bool {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id {
            u = username.strip();
            if u in r.shared_with {
                r.shared_with.remove(u);
                return True;
            }
            return False;
        }
    }
    return False;
}

def:protect shared_with_me -> list[Recipe] {
    result: list[Recipe] = [];
    for r in allroots() {
        if jid(r) == jid(root) { continue; }
        for recipe in [r -->][?:Recipe] {
            result.append(recipe);
        }
    }
    return result;
}
