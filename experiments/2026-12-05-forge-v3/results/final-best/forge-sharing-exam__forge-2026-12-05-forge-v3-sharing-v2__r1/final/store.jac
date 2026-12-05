node Recipe {
    has title: str,
        ingredients: str,
        instructions: str;
}

node Profile {
    has username: str;
}

def:protect ensure_profile() -> None {
    if len([root -->][?:Profile]) > 0 { return; }
    made = root ++> Profile(username="user");
    grant(made, level=AccessLevel.READ);
}

def:protect add_recipe(title: str, ingredients: str, instructions: str) -> Recipe | None {
    if not title.strip() or not ingredients.strip() or not instructions.strip() {
        return None;
    }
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
