node Profile {
    has username: str;
}

node Recipe {
    has title: str;
    has ingredients: str;
    has instructions: str;
    has shared_with: list[str] = [];
}

def:protect ensure_profile(username: str) -> None {
    if len([root -->][?:Profile]) > 0 { return; }
    made = root ++> Profile(username=username.strip());
    grant(made, level=AccessLevel.READ);
}

def find_root_by_username(username: str) -> Root | None {
    for r in allroots() {
        for p in [r -->][?:Profile] {
            if p.username == username { return r; }
        }
    }
    return None;
}

def:protect find_own_recipe(recipe_id: str) -> Recipe | None {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id { return r; }
    }
    return None;
}

def:protect get_any_recipe(recipe_id: str) -> Recipe | None {
    recipe: Recipe | None = None;
    recipe = find_own_recipe(recipe_id);
    if recipe is not None { return recipe; }
    for r in allroots() {
        if jid(r) == jid(root) { continue; }
        for rec in [r -->][?:Recipe] {
            if jid(rec) == recipe_id { return rec; }
        }
    }
    return None;
}

def:protect can_edit_recipe(recipe_id: str) -> bool {
    return find_own_recipe(recipe_id) is not None;
}

def:protect add_recipe(title: str, ingredients: str, instructions: str) -> Recipe | None {
    if not title.strip() or not ingredients.strip() or not instructions.strip() {
        return None;
    }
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
    return find_own_recipe(recipe_id);
}

def:protect update_recipe(recipe_id: str, title: str, ingredients: str, instructions: str) -> bool {
    recipe = find_own_recipe(recipe_id);
    if recipe is None { return False; }
    if not title.strip() or not ingredients.strip() or not instructions.strip() {
        return False;
    }
    recipe.title = title.strip();
    recipe.ingredients = ingredients.strip();
    recipe.instructions = instructions.strip();
    return True;
}

def:protect delete_recipe(recipe_id: str) -> bool {
    recipe = find_own_recipe(recipe_id);
    if recipe is None { return False; }
    del recipe;
    return True;
}

def:protect share_recipe(recipe_id: str, username: str) -> bool {
    recipe = find_own_recipe(recipe_id);
    if recipe is None { return False; }
    username = username.strip();
    if username in recipe.shared_with { return False; }
    target_root = find_root_by_username(username);
    if target_root is None or jid(target_root) == jid(root) { return False; }
    recipe.shared_with.append(username);
    return True;
}

def:protect unshare_recipe(recipe_id: str, username: str) -> bool {
    recipe = find_own_recipe(recipe_id);
    if recipe is None { return False; }
    username = username.strip();
    if username not in recipe.shared_with { return False; }
    recipe.shared_with.remove(username);
    return True;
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
