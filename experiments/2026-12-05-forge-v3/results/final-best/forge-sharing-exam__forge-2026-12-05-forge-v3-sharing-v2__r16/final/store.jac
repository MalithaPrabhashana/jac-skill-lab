import from jaclang { JacRuntime as Jac }
import from uuid { UUID }

node Profile {
    has username: str;
}

node Recipe {
    has title: str,
        ingredients: str,
        instructions: str;
}

def:protect ensure_profile(username: str) -> None {
    if len([root -->][?:Profile]) > 0 { return; }
    made = root ++> Profile(username=username.strip());
    grant(made, level="READ");
}

def:protect add_recipe(title: str, ingredients: str, instructions: str) -> Recipe | None {
    if not title.strip() { return None; }
    return root ++> Recipe(
        title=title.strip(),
        ingredients=ingredients.strip(),
        instructions=instructions.strip()
    );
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
    recipe = get_recipe(recipe_id);
    if recipe is None { return False; }
    recipe.title = title.strip();
    recipe.ingredients = ingredients.strip();
    recipe.instructions = instructions.strip();
    return True;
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

def find_root_by_username(username: str) -> Root | None {
    for r in allroots() {
        for p in [r -->][?:Profile] {
            if p.username.lower() == username.strip().lower() { return r; }
        }
    }
    return None;
}

def:protect share_recipe(recipe_id: str, username: str) -> bool {
    recipe = get_recipe(recipe_id);
    if recipe is None { return False; }
    target_root = find_root_by_username(username);
    if target_root is None { return False; }
    if jid(target_root) == jid(root) { return False; }
    Jac.allow_root(recipe, UUID(jid(target_root)), "READ");
    return True;
}

def:protect unshare_recipe(recipe_id: str, username: str) -> bool {
    recipe = get_recipe(recipe_id);
    if recipe is None { return False; }
    target_root = find_root_by_username(username);
    if target_root is None { return False; }
    Jac.disallow_root(recipe, UUID(jid(target_root)));
    return True;
}

def:protect list_shared_with_me -> list[tuple[str, Recipe]] {
    result: list[tuple[str, Recipe]] = [];
    for r in allroots() {
        if jid(r) == jid(root) { continue; }
        for p in [r -->][?:Profile] {
            for recipe in [r -->][?:Recipe] {
                result.append((p.username, recipe));
            }
        }
    }
    return result;
}
