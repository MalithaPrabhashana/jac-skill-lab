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
    grant(made, level="read");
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
        if jid(r) == recipe_id { return r; }
    }
    return None;
}

def:protect update_recipe(recipe_id: str, title: str, ingredients: str, instructions: str) -> bool {
    r = get_recipe(recipe_id);
    if r is None { return False; }
    r.title = title.strip();
    r.ingredients = ingredients.strip();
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
    recipe = get_recipe(recipe_id);
    if recipe is None { return False; }
    target = find_root_by_username(username.strip());
    if target is None { return False; }
    target_id = jid(target);
    if len([edge recipe ->:SharedWith:->]) > 0 {
        for e in [edge recipe ->:SharedWith:->] {
            del e;
        }
    }
    recipe +>:SharedWith:+> target;
    Jac.allow_root(recipe, UUID(target_id), "read");
    return True;
}

def:protect unshare_recipe(recipe_id: str) -> bool {
    recipe = get_recipe(recipe_id);
    if recipe is None { return False; }
    for e in [edge recipe ->:SharedWith:->] {
        del e;
    }
    return True;
}

def:protect get_shared_target_username(recipe_id: str) -> str | None {
    recipe = get_recipe(recipe_id);
    if recipe is None { return None; }
    targets = [recipe ->:SharedWith:->];
    if len(targets) == 0 { return None; }
    target_root = targets[0];
    for p in [target_root -->][?:Profile] {
        return p.username;
    }
    return None;
}

walker ListSharedRecipes {
    has reports: list[Recipe] = [];
    can start with Root entry { visit [-->][?:Recipe]; }
    can each with Recipe entry { report here; }
}

def:pub shared_with_me -> list[Recipe] {
    result: list[Recipe] = [];
    for r in allroots() {
        if jid(r) == jid(root) { continue; }
        for recipe in [r -->][?:Recipe] {
            targets = [edge recipe ->:SharedWith:->];
            for target in targets {
                if jid(target) == jid(root) { result.append(recipe); }
            }
        }
    }
    return result;
}
