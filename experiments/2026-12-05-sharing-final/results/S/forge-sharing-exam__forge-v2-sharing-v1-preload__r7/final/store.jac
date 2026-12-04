
node Profile {
    has username: str;
}

node Recipe {
    has title: str;
    has ingredients: str;
    has instructions: str;
    has shared_usernames: list[str] = [];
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

def:protect add_recipe(title: str, ingredients: str, instructions: str) -> Recipe | None {
    if not title.strip() { return None; }
    return root ++> Recipe(
        title=title.strip(),
        ingredients=ingredients.strip(),
        instructions=instructions.strip()
    );
}

def:protect list_recipes -> list[Recipe] {
    return [root -->][?:Recipe];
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

def:protect get_recipe(recipe_id: str) -> Recipe | None {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id {
            return r;
        }
    }
    return None;
}

def:protect share_recipe(recipe_id: str, username: str) -> bool {
    r = get_recipe(recipe_id);
    if r is None { return False; }
    target_username: str = username.strip();
    target = find_root_by_username(target_username);
    if target is None or jid(target) == jid(root) { return False; }
    if target_username not in r.shared_usernames {
        r.shared_usernames.append(target_username);
    }
    return True;
}

def:protect unshare_recipe(recipe_id: str, username: str) -> bool {
    r = get_recipe(recipe_id);
    if r is None { return False; }
    target_username: str = username.strip();
    if target_username in r.shared_usernames {
        r.shared_usernames.remove(target_username);
        return True;
    }
    return False;
}

def:protect shared_with_me -> list[Recipe] {
    result: list[Recipe] = [];
    my_username: str = "";
    for p in [root -->][?:Profile] {
        my_username = p.username;
        break;
    }
    if not my_username { return result; }
    for r in allroots() {
        if jid(r) == jid(root) { continue; }
        for rec in [r -->][?:Recipe] {
            if my_username in rec.shared_usernames {
                result.append(rec);
            }
        }
    }
    return result;
}
