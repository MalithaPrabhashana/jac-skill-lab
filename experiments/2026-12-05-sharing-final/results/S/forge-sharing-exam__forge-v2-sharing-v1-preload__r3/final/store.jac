node Recipe {
    has title: str,
        ingredients: str,
        instructions: str;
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
