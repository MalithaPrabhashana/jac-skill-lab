
node Profile {
    has username: str;
}

node Recipe {
    has title: str,
        ingredients: str,
        instructions: str,
        created_at: int;
}

edge SharedWith: Recipe --> Root {}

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

def:protect add_recipe(title: str, ingredients: str, instructions: str) -> Recipe | None {
    if not title.strip() { return None; }
    recipe = root ++> Recipe(
        title=title.strip(),
        ingredients=ingredients.strip(),
        instructions=instructions.strip(),
        created_at=0
    );
    return recipe;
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

def:protect delete_recipe(recipe_id: str) -> bool {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id {
            del r;
            return True;
        }
    }
    return False;
}

def:protect share_recipe(recipe_id: str, username: str) -> bool {
    recipe = get_recipe(recipe_id);
    if recipe is None { return False; }
    target = find_root_by_username(username.strip());
    if target is None or jid(target) == jid(root) { return False; }
    recipe +>:SharedWith:+> target;
    return True;
}

def:protect unshare_recipe(recipe_id: str, username: str) -> bool {
    recipe = get_recipe(recipe_id);
    if recipe is None { return False; }
    target = find_root_by_username(username.strip());
    if target is None { return False; }
    shared_roots = [recipe ->:SharedWith:->];
    if target not in shared_roots { return False; }
    del [edge recipe ->:SharedWith:->];
    for root_node in shared_roots {
        if jid(root_node) != jid(target) {
            recipe +>:SharedWith:+> root_node;
        }
    }
    return True;
}

obj RecipeSummary {
    has id: str,
        title: str,
        owner: str | None = None;
}

def:protect shared_with_me -> list[RecipeSummary] {
    result: list[RecipeSummary] = [];
    for r in allroots() {
        if jid(r) == jid(root) { continue; }
        profile_list = [r -->][?:Profile];
        owner_name: str | None = None;
        if len(profile_list) > 0 { owner_name = profile_list[0].username; }
        for recipe in [r -->][?:Recipe] {
            shared_with_roots = [recipe ->:SharedWith:->];
            if root in shared_with_roots {
                result.append(RecipeSummary(id=jid(recipe), title=recipe.title, owner=owner_name));
            }
        }
    }
    return result;
}

def:protect get_shared_recipe(recipe_id: str) -> Recipe | None {
    for r in allroots() {
        if jid(r) == jid(root) { continue; }
        for recipe in [r -->][?:Recipe] {
            if jid(recipe) == recipe_id {
                shared_with_roots = [recipe ->:SharedWith:->];
                if root in shared_with_roots {
                    return recipe;
                }
            }
        }
    }
    return None;
}
