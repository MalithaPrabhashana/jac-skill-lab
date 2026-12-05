node Profile {
    has username: str;
}

node Recipe {
    has title: str;
    has ingredients: list[str];
    has instructions: str;
    has shared_with: list[str] = [];
}

def:pub ensure_profile(username: str) -> None {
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

def:protect add_recipe(title: str, ingredients: list[str], instructions: str) -> Recipe | None {
    if not title.strip() { return None; }
    return root ++> Recipe(title=title.strip(), ingredients=ingredients, instructions=instructions.strip());
}

def:protect list_my_recipes() -> list[Recipe] {
    return [root -->][?:Recipe];
}

def:protect get_recipe(recipe_id: str) -> Recipe | None {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id { return r; }
    }
    return None;
}

def:protect get_shared_recipe(recipe_id: str) -> Recipe | None {
    my_id: str = jid(root);
    for r in allroots() {
        if jid(r) == my_id { continue; }
        for rec in [r -->][?:Recipe] {
            if jid(rec) == recipe_id and my_id in rec.shared_with { return rec; }
        }
    }
    return None;
}

def:protect share_recipe(recipe_id: str, username: str) -> bool {
    r = get_recipe(recipe_id);
    if r is None { return False; }
    target = find_root_by_username(username.strip());
    if target is None or jid(target) == jid(root) { return False; }
    target_id = jid(target);
    if target_id in r.shared_with { return False; }
    r.shared_with.append(target_id);
    return True;
}

def:protect unshare_recipe(recipe_id: str, username: str) -> bool {
    r = get_recipe(recipe_id);
    if r is None { return False; }
    target = find_root_by_username(username.strip());
    if target is None { return False; }
    target_id = jid(target);
    if target_id not in r.shared_with { return False; }
    r.shared_with.remove(target_id);
    return True;
}

def:protect get_shared_users(recipe_id: str) -> list[str] {
    r = get_recipe(recipe_id);
    if r is None { return []; }
    result: list[str] = [];
    for user_id in r.shared_with {
        for root_obj in allroots() {
            if jid(root_obj) == user_id {
                for p in [root_obj -->][?:Profile] {
                    result.append(p.username);
                }
            }
        }
    }
    return result;
}

def:protect shared_with_me() -> list[dict[str, str]] {
    result: list[dict[str, str]] = [];
    my_id: str = jid(root);
    for r in allroots() {
        if jid(r) == my_id { continue; }
        owner_name: str = "";
        for p in [r -->][?:Profile] {
            owner_name = p.username;
        }
        for rec in [r -->][?:Recipe] {
            if my_id in rec.shared_with {
                result.append({
                    "id": jid(rec),
                    "title": rec.title,
                    "owner": owner_name
                });
            }
        }
    }
    return result;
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
