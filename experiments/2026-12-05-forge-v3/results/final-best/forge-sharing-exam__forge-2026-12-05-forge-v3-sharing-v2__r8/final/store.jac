import from jaclang { JacRuntime as Jac }
import from uuid { UUID }

node Profile {
    has username: str;
}

node Recipe {
    has title: str;
    has ingredients: str;
    has instructions: str;
}

def:protect ensure_profile(username: str) -> None {
    if len([root -->][?:Profile]) > 0 { return; }
    made = root ++> Profile(username=username.strip());
    grant(made, level=AccessLevel.READ);
}

def:protect add_recipe(title: str, ingredients: str, instructions: str) -> Recipe | None {
    if not title.strip() or not ingredients.strip() or not instructions.strip() { return None; }
    return root ++> Recipe(title=title.strip(), ingredients=ingredients.strip(), instructions=instructions.strip());
}

def:protect list_my_recipes -> list[Recipe] {
    return [root -->][?:Recipe];
}

def:protect get_recipe(recipe_id: str) -> Recipe | None {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id { return r; }
    }
    return None;
}

def:protect update_recipe(recipe_id: str, title: str, ingredients: str, instructions: str) -> bool {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id {
            r.title = title.strip();
            r.ingredients = ingredients.strip();
            r.instructions = instructions.strip();
            return True;
        }
    }
    return False;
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

def:protect share_recipe(recipe_id: str, target_username: str) -> bool {
    recipe = get_recipe(recipe_id);
    if recipe is None { return False; }

    target_root = find_root_by_username(target_username);
    if target_root is None { return False; }

    Jac.allow_root(recipe, UUID(jid(target_root)), AccessLevel.READ);  # jac:ignore[E1053]
    return True;
}

def:protect unshare_recipe(recipe_id: str, target_username: str) -> bool {
    recipe = get_recipe(recipe_id);
    if recipe is None { return False; }

    target_root = find_root_by_username(target_username);
    if target_root is None { return False; }

    Jac.disallow_root(recipe, UUID(jid(target_root)));
    return True;
}

def:protect get_shared_recipes -> list[Recipe] {
    result: list[Recipe] = [];
    for r in allroots() {
        if jid(r) == jid(root) { continue; }
        for recipe in [r -->][?:Recipe] {
            result.append(recipe);
        }
    }
    return result;
}

def find_root_by_username(username: str) -> Root | None {
    for r in allroots() {
        for p in [r -->][?:Profile] {
            if p.username == username.strip() { return r; }
        }
    }
    return None;
}
