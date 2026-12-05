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

edge SharedWith: Recipe --> Root {}

def:protect ensure_profile(username: str) -> None {
    if len([root -->][?:Profile]) > 0 { return; }
    made = root ++> Profile(username=username.strip());
    grant(made);
}

def:protect add_recipe(title: str, ingredients: str, instructions: str) -> Recipe | None {
    if not title.strip() { return None; }
    return root ++> Recipe(title=title.strip(), ingredients=ingredients.strip(), instructions=instructions.strip());
}

def:protect list_recipes -> list[Recipe] {
    return [root -->][?:Recipe];
}

def:protect get_recipe(recipe_id: str) -> Recipe | None {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id {
            return r;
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
            return True;
        }
    }
    return False;
}

def find_own_recipe(recipe_id: str) -> Recipe | None {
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
    r = find_own_recipe(recipe_id);
    if r is None { return False; }
    target = find_root_by_username(username.strip());
    if target is None { return False; }
    if jid(root) == jid(target) { return False; }
    for edge_obj in [edge r ->:SharedWith:-> target] {
        return True;
    }
    r +>:SharedWith:+> target;
    Jac.allow_root(r, UUID(jid(target)));
    return True;
}

def:protect unshare_recipe(recipe_id: str, username: str) -> bool {
    r = find_own_recipe(recipe_id);
    if r is None { return False; }
    target = find_root_by_username(username.strip());
    if target is None { return False; }
    for edge_obj in [edge r ->:SharedWith:-> target] {
        del [edge r ->:SharedWith:-> target];
        Jac.disallow_root(r, UUID(jid(target)));
        return True;
    }
    return False;
}

def:protect get_shared_recipes -> list[Recipe] {
    result: list[Recipe] = [];
    for r in allroots() {
        if jid(r) == jid(root) { continue; }
        for recipe in [r -->][?:Recipe] {
            result.append(recipe);
        }
    }
    return result;
}

def:protect get_recipe_owner(recipe_id: str) -> str | None {
    for r in allroots() {
        for recipe in [r -->][?:Recipe] {
            if jid(recipe) == recipe_id {
                for p in [r -->][?:Profile] {
                    return p.username;
                }
            }
        }
    }
    return None;
}
