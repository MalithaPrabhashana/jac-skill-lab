node User { has username: str; }
node Recipe { has title: str; has ingredients: str; has instructions: str; has owner: str; }
edge IsSharedWith: Recipe --> User {}

def:pub ensure_user_exists(username: str) -> User {
    for u in [root -->][?:User] {
        if u.username == username { return u; }
    }
    u = User(username=username);
    root ++> u;
    return u;
}

def:pub add_recipe(title: str, ingredients: str, instructions: str, owner: str) -> Recipe | None {
    if not title.strip() or not ingredients.strip() or not instructions.strip() { return None; }
    ensure_user_exists(owner);
    r = Recipe(title=title.strip(), ingredients=ingredients.strip(), instructions=instructions.strip(), owner=owner);
    root ++> r;
    return r;
}

def:pub list_recipes(username: str) -> list[Recipe] {
    result: list[Recipe] = [];
    for r in [root -->][?:Recipe] {
        if r.owner == username { result.append(r); }
    }
    return result;
}

def:pub get_recipe(recipe_id: str) -> Recipe | None {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id { return r; }
    }
    return None;
}

def:pub get_available_recipes(username: str) -> list[dict[str, any]] {
    result: list[dict[str, any]] = [];
    target_user: User | None = None;

    for u in [root -->][?:User] {
        if u.username == username { target_user = u; break; }
    }

    for r in [root -->][?:Recipe] {
        if r.owner == username {
            result.append({"id": jid(r), "title": r.title, "owner": r.owner, "own": True});
        } elif target_user is not None {
            for shared_with in [r ->:IsSharedWith:->][?:User] {
                if jid(shared_with) == jid(target_user) {
                    result.append({"id": jid(r), "title": r.title, "owner": r.owner, "own": False});
                }
            }
        }
    }
    return result;
}

def:pub share_recipe(recipe_id: str, owner: str, target_username: str) -> bool {
    recipe: Recipe | None = None;
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id { recipe = r; break; }
    }

    if recipe is None or recipe.owner != owner { return False; }

    target_user = ensure_user_exists(target_username);
    recipe +>:IsSharedWith:+> target_user;
    return True;
}

def:pub unshare_recipe(recipe_id: str, owner: str, target_username: str) -> bool {
    recipe: Recipe | None = None;
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id { recipe = r; break; }
    }

    if recipe is None or recipe.owner != owner { return False; }

    target_user: User | None = None;
    for u in [root -->][?:User] {
        if u.username == target_username { target_user = u; break; }
    }

    if target_user is None { return False; }

    shared_users: list[User] = [];
    for user in [recipe ->:IsSharedWith:->][?:User] {
        if jid(user) != jid(target_user) {
            shared_users.append(user);
        }
    }

    del [edge recipe ->:IsSharedWith:->];

    for user in shared_users {
        recipe +>:IsSharedWith:+> user;
    }

    return True;
}

def:pub get_recipe_shareable_with(recipe_id: str, owner: str) -> list[str] {
    recipe: Recipe | None = None;
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id { recipe = r; break; }
    }

    if recipe is None or recipe.owner != owner { return []; }

    result: list[str] = [];
    shared_usernames: set[str] = set();
    for user in [recipe ->:IsSharedWith:->][?:User] {
        shared_usernames.add(user.username);
    }

    for u in [root -->][?:User] {
        if u.username not in shared_usernames { result.append(u.username); }
    }

    return result;
}

def:pub delete_recipe(recipe_id: str, owner: str) -> bool {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id and r.owner == owner {
            del r;
            return True;
        }
    }
    return False;
}

def:pub can_view_recipe(recipe_id: str, viewer: str) -> bool {
    recipe: Recipe | None = None;
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id { recipe = r; break; }
    }

    if recipe is None { return False; }
    if recipe.owner == viewer { return True; }

    target_user: User | None = None;
    for u in [root -->][?:User] {
        if u.username == viewer { target_user = u; break; }
    }

    if target_user is None { return False; }

    for shared_with in [recipe ->:IsSharedWith:->][?:User] {
        if jid(shared_with) == jid(target_user) { return True; }
    }

    return False;
}
