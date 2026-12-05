import from jaclang { JacRuntime as Jac }
import from uuid { UUID }

node Profile {
    has username: str;
}

node Recipe {
    has title: str,
        ingredients: list[str] = [],
        instructions: str = "";
}

def:protect ensure_profile(username: str) -> None {
    if len([root -->][?:Profile]) > 0 { return; }
    made = root ++> Profile(username=username.strip());
    grant(made, level=AccessLevel.READ);
}

def:protect add_recipe(title: str, ingredients: list[str], instructions: str) -> Recipe | None {
    if not title.strip() { return None; }
    return root ++> Recipe(
        title=title.strip(),
        ingredients=ingredients,
        instructions=instructions.strip()
    );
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

def:protect update_recipe(recipe_id: str, title: str, ingredients: list[str], instructions: str) -> bool {
    r = get_recipe(recipe_id);
    if r is None { return False; }
    r.title = title.strip();
    r.ingredients = ingredients;
    r.instructions = instructions.strip();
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
            if p.username == username { return r; }
        }
    }
    return None;
}

def:protect share_recipe(recipe_id: str, username: str) -> bool {
    r = get_recipe(recipe_id);
    if r is None { return False; }
    target = find_root_by_username(username.strip());
    if target is None { return False; }
    if jid(target) == jid(root) { return False; }
    Jac.allow_root(r, UUID(jid(target)), "read");
    return True;
}

def:protect unshare_recipe(recipe_id: str, username: str) -> bool {
    r = get_recipe(recipe_id);
    if r is None { return False; }
    target = find_root_by_username(username.strip());
    if target is None { return False; }
    Jac.disallow_root(r, UUID(jid(target)));
    return True;
}

def:protect get_shared_with_me -> list[Recipe] {
    result: list[Recipe] = [];
    for r in allroots() {
        if jid(r) == jid(root) { continue; }
        for rec in [r -->][?:Recipe] {
            result.append(rec);
        }
    }
    return result;
}
