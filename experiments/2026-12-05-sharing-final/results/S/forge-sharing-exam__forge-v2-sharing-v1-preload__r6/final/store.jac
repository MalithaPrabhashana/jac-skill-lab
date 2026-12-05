node Profile {
    has username: str;
}

node Recipe {
    has title: str;
    has ingredients: str;
    has instructions: str;
    has created_at: int;
}

edge SharedWith: Recipe --> Profile {
    has by_root_id: str;
}

obj RecipeSummary {
    has id: str;
    has title: str;
    has shared_with: list[str] = [];
}

obj SharedRecipeSummary {
    has id: str;
    has title: str;
    has shared_by: str;
}

def:protect ensure_profile(username: str) -> None {
    if len([root -->][?:Profile]) > 0 {
        return;
    }
    root ++> Profile(username=username.strip());
}

def:protect find_root_by_username(username: str) -> Root | None {
    for r in allroots() {
        for p in [r -->][?:Profile] {
            if p.username == username {
                return r;
            }
        }
    }
    return None;
}

def:protect add_recipe(title: str, ingredients: str, instructions: str) -> Recipe | None {
    if not title.strip() or not ingredients.strip() or not instructions.strip() {
        return None;
    }
    import time;
    return root ++> Recipe(
        title=title.strip(),
        ingredients=ingredients.strip(),
        instructions=instructions.strip(),
        created_at=int(time.time())
    );
}

def:protect list_recipes -> list[Recipe] {
    return sorted([root -->][?:Recipe], key=lambda (r: Recipe) -> int { return -r.created_at; });
}

def:protect get_recipe(recipe_id: str) -> Recipe | None {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id {
            return r;
        }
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
    r = get_recipe(recipe_id);
    if r is None {
        return False;
    }
    target = find_root_by_username(username.strip());
    if target is None or jid(target) == jid(root) {
        return False;
    }
    for target_profile in [target -->][?:Profile] {
        already_shared = len([edge r ->:SharedWith:by_root_id == jid(root):-> target_profile]);
        if already_shared > 0 {
            return True;
        }
        r +>:SharedWith(by_root_id=jid(root)):+> target_profile;
        return True;
    }
    return False;
}

def:protect unshare_recipe(recipe_id: str, username: str) -> bool {
    r = get_recipe(recipe_id);
    if r is None {
        return False;
    }
    target = find_root_by_username(username.strip());
    if target is None {
        return False;
    }
    for target_profile in [target -->][?:Profile] {
        del [edge r ->:SharedWith:by_root_id == jid(root):-> target_profile];
        return True;
    }
    return False;
}

def:protect get_shared_users(recipe_id: str) -> list[str] {
    r = get_recipe(recipe_id);
    if r is None {
        return [];
    }
    users: list[str] = [];
    for profile in [r ->:SharedWith:by_root_id == jid(root):->] {
        users.append(profile.username);
    }
    return users;
}

def:protect shared_with_me -> list[SharedRecipeSummary] {
    result: list[SharedRecipeSummary] = [];
    my_profiles = [root -->][?:Profile];
    if len(my_profiles) == 0 {
        return result;
    }
    my_profile = my_profiles[0];

    for other_root in allroots() {
        if jid(other_root) == jid(root) {
            continue;
        }
        owner_username: str = "";
        for profile in [other_root -->][?:Profile] {
            owner_username = profile.username;
        }
        for r in [other_root -->][?:Recipe] {
            shared_profiles = [r ->:SharedWith:-> my_profile];
            if len(shared_profiles) > 0 {
                result.append(SharedRecipeSummary(
                    id=jid(r),
                    title=r.title,
                    shared_by=owner_username
                ));
            }
        }
    }
    return result;
}

def:protect get_shared_recipe(recipe_id: str) -> Recipe | None {
    my_profiles = [root -->][?:Profile];
    if len(my_profiles) == 0 {
        return None;
    }
    my_profile = my_profiles[0];

    for other_root in allroots() {
        if jid(other_root) == jid(root) {
            continue;
        }
        for r in [other_root -->][?:Recipe] {
            if jid(r) == recipe_id {
                shared_profiles = [r ->:SharedWith:-> my_profile];
                if len(shared_profiles) > 0 {
                    return r;
                }
            }
        }
    }
    return None;
}
