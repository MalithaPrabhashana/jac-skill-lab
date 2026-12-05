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
    if not title.strip() or not ingredients.strip() or not instructions.strip() { return None; }
    return root ++> Recipe(
        title=title.strip(),
        ingredients=ingredients.strip(),
        instructions=instructions.strip()
    );
}

def:protect list_my_recipes -> list[Recipe] {
    return [root -->][?:Recipe];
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

def:protect get_recipe(recipe_id: str) -> Recipe | None {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id {
            return r;
        }
    }
    return None;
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
    recipe = get_recipe(recipe_id);
    if recipe is None { return False; }
    target_root: Root | None = None;
    target_root = find_root_by_username(username.strip());
    if target_root is None { return False; }
    if jid(target_root) == jid(root) { return False; }
    Jac.allow_root(recipe, UUID(jid(target_root)), "READ");
    return True;
}

def:protect unshare_recipe(recipe_id: str, username: str) -> bool {
    recipe: Recipe | None = None;
    recipe = get_recipe(recipe_id);
    if recipe is None { return False; }
    target_root: Root | None = None;
    target_root = find_root_by_username(username.strip());
    if target_root is None { return False; }
    Jac.disallow_root(recipe, UUID(jid(target_root)));
    return True;
}

def:protect list_shared_with_me -> list[Recipe] {
    result: list[Recipe] = [];
    for r in allroots() {
        if jid(r) == jid(root) { continue; }
        for recipe in [r -->][?:Recipe] {
            result.append(recipe);
        }
    }
    return result;
}

def:protect get_username -> str {
    profiles: list[Profile] = [root -->][?:Profile];
    if len(profiles) > 0 { return profiles[0].username; }
    return "Unknown";
}

obj RecipeWithOwner {
    has id: str,
        title: str,
        ingredients: str,
        instructions: str,
        owner: str,
        is_shared: bool;
}

def:protect list_recipes_with_owner -> list[RecipeWithOwner] {
    result: list[RecipeWithOwner] = [];

    for recipe in list_my_recipes() {
        result.append(RecipeWithOwner(
            id=jid(recipe),
            title=recipe.title,
            ingredients=recipe.ingredients,
            instructions=recipe.instructions,
            owner=get_username(),
            is_shared=False
        ));
    }

    for r in allroots() {
        if jid(r) == jid(root) { continue; }
        owner_name: str = "Unknown";
        for p in [r -->][?:Profile] {
            owner_name = p.username;
            break;
        }
        for recipe in [r -->][?:Recipe] {
            result.append(RecipeWithOwner(
                id=jid(recipe),
                title=recipe.title,
                ingredients=recipe.ingredients,
                instructions=recipe.instructions,
                owner=owner_name,
                is_shared=True
            ));
        }
    }

    return result;
}
