import from jaclang { JacRuntime as Jac }
import from uuid { UUID }

node Profile {
    has username: str;
}

node Recipe {
    has title: str,
        ingredients: str,
        instructions: str,
        owner_id: str;
}

edge SharedWith: Recipe --> Root {}

def:protect ensure_profile(username: str) -> None {
    if len([root -->][?:Profile]) > 0 { return; }
    made = root ++> Profile(username=username.strip());
    grant(made, level=AccessLevel.READ);
}

def:protect add_recipe(title: str, ingredients: str, instructions: str) -> Recipe | None {
    if not title.strip() or not ingredients.strip() or not instructions.strip() {
        return None;
    }
    recipe = root ++> Recipe(
        title=title.strip(),
        ingredients=ingredients.strip(),
        instructions=instructions.strip(),
        owner_id=jid(root)
    );
    return recipe;
}

def:protect list_recipes -> list[Recipe] {
    return [root -->][?:Recipe];
}

def:protect get_recipe(recipe_id: str) -> Recipe | None {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id {
            return r;
        }
    }
    return None;
}

def:pub remove_recipe(recipe_id: str) -> bool {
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

def:pub share_recipe(recipe_id: str, username: str) -> bool {
    recipe = get_recipe(recipe_id);
    if recipe is None { return False; }
    target_root = find_root_by_username(username.strip());
    if target_root is None { return False; }
    if jid(target_root) == jid(root) { return False; }
    Jac.allow_root(recipe, UUID(jid(target_root)), AccessLevel.READ);  # jac:ignore[E1053]
    return True;
}

def:pub unshare_recipe(recipe_id: str, username: str) -> bool {
    recipe = get_recipe(recipe_id);
    if recipe is None { return False; }
    target_root = find_root_by_username(username.strip());
    if target_root is None { return False; }
    Jac.disallow_root(recipe, UUID(jid(target_root)));  # jac:ignore[E1053]
    return True;
}

def:protect is_recipe_owner(recipe_id: str) -> bool {
    recipe = get_recipe(recipe_id);
    if recipe is None { return False; }
    return recipe.owner_id == jid(root);
}

def:protect get_my_root_id -> str {
    return jid(root);
}
