import from jaclang { JacRuntime as Jac }
import from uuid { UUID }

node Recipe {
    has title: str,
        ingredients: list[str],
        instructions: str;
}

node Profile {
    has username: str;
}

def:protect ensure_profile(username: str) -> None {
    if len([root -->][?:Profile]) > 0 { return; }
    made = root ++> Profile(username=username.strip());
    grant(made);
}

def:protect add_recipe(title: str, ingredients: list[str], instructions: str) -> Recipe | None {
    if not title.strip() { return None; }
    return root ++> Recipe(
        title=title.strip(),
        ingredients=[i.strip() for i in ingredients if i.strip()],
        instructions=instructions.strip()
    );
}

def:protect list_recipes -> list[Recipe] {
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

def find_own_recipe(recipe_id: str) -> Recipe | None {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id { return r; }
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
    r = find_own_recipe(recipe_id);
    if r is None { return False; }
    target = find_root_by_username(username.strip());
    if target is None { return False; }
    Jac.allow_root(r, UUID(jid(target)), 'READ');
    return True;
}

def:protect unshare_recipe(recipe_id: str, username: str) -> bool {
    r = find_own_recipe(recipe_id);
    if r is None { return False; }
    target = find_root_by_username(username.strip());
    if target is None { return False; }
    Jac.disallow_root(r, UUID(jid(target)));
    return True;
}

def:protect get_recipe(recipe_id: str) -> Recipe | None {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id { return r; }
    }
    return None;
}

def:protect is_my_recipe(recipe_id: str) -> bool {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id { return True; }
    }
    return False;
}

walker:protect SharedWithMe {
    has reports: list[dict[str, any]] = [];

    can step with Root entry {
        visit [root -->][?:Recipe];
    }

    can each with Recipe entry {
        report {
            "id": jid(here),
            "title": here.title,
            "owner": "",
        };
    }
}

def:protect list_shared -> list[dict[str, any]] {
    result: list[dict[str, any]] = [];
    for r in allroots() {
        if jid(r) == jid(root) { continue; }
        for recipe in [r -->][?:Recipe] {
            owner_username: str = "";
            for p in [r -->][?:Profile] {
                owner_username = p.username;
                break;
            }
            result.append({
                "id": jid(recipe),
                "title": recipe.title,
                "owner": owner_username,
                "owner_root": jid(r),
            });
        }
    }
    return result;
}
