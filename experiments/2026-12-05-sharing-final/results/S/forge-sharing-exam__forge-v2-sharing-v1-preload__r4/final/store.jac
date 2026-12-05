node Profile {
    has username: str;
}

node Recipe {
    has title: str;
    has ingredients: str;
    has instructions: str;
}

node Sharing {
    has recipe_id: str;
    has shared_with_username: str;
}

def:protect ensure_profile(username: str) -> None {
    if len([root -->][?:Profile]) > 0 { return; }
    made = root ++> Profile(username=username.strip());
    grant(made, level=AccessLevel.READ);
}

def:priv find_root_by_username(username: str) -> Root | None {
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
        instructions=instructions.strip()
    );
    return recipe;
}

def:protect list_my_recipes -> list[Recipe] {
    return [root -->][?:Recipe];
}

def:protect get_recipe(recipe_id: str) -> Recipe | None {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id { return r; }
    }
    for r in allroots() {
        if jid(r) == jid(root) { continue; }
        for recipe in [r -->][?:Recipe] {
            if jid(recipe) == recipe_id { return recipe; }
        }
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
            for s in [root -->][?:Sharing] {
                if s.recipe_id == recipe_id {
                    del s;
                }
            }
            return True;
        }
    }
    return False;
}

def:protect share_recipe(recipe_id: str, username: str) -> bool {
    recipe = None;
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id {
            recipe = r;
            break;
        }
    }
    if recipe is None { return False; }

    target = find_root_by_username(username.strip());
    if target is None or jid(target) == jid(root) { return False; }

    for s in [root -->][?:Sharing] {
        if s.recipe_id == recipe_id and s.shared_with_username == username.strip() {
            return False;
        }
    }

    root ++> Sharing(recipe_id=recipe_id, shared_with_username=username.strip());
    return True;
}

def:protect stop_sharing_recipe(recipe_id: str, username: str) -> bool {
    for s in [root -->][?:Sharing] {
        if s.recipe_id == recipe_id and s.shared_with_username == username.strip() {
            del s;
            return True;
        }
    }
    return False;
}

def:protect get_sharing_list(recipe_id: str) -> list[str] {
    result: list[str] = [];
    for s in [root -->][?:Sharing] {
        if s.recipe_id == recipe_id {
            result.append(s.shared_with_username);
        }
    }
    return result;
}

def:protect shared_with_me -> list[tuple[str, Recipe]] {
    result: list[tuple[str, Recipe]] = [];
    for r in allroots() {
        if jid(r) == jid(root) { continue; }
        for profile in [r -->][?:Profile] {
            for recipe in [r -->][?:Recipe] {
                result.append((profile.username, recipe));
            }
        }
    }
    return result;
}
