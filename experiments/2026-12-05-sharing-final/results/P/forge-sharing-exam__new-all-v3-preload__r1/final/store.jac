node Recipe {
    has title: str,
        ingredients: str,
        instructions: str;
}

node Share {
    has recipe_id: str,
        owner: str,
        recipient: str,
        title: str,
        ingredients: str,
        instructions: str;
}

def:protect add_recipe(title: str, ingredients: str, instructions: str) -> Recipe | None {
    if not title.strip() { return None; }
    return root ++> Recipe(title=title, ingredients=ingredients, instructions=instructions);
}

def:protect list_my_recipes -> list[Recipe] {
    return [root -->][?:Recipe];
}

def:protect update_recipe(recipe_id: str, title: str, ingredients: str, instructions: str) -> bool {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id {
            r.title = title;
            r.ingredients = ingredients;
            r.instructions = instructions;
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

def:pub share_recipe(recipe_id: str, owner: str, recipient: str, title: str, ingredients: str, instructions: str) -> bool {
    for s in [root -->][?:Share] {
        if s.recipe_id == recipe_id and s.owner == owner and s.recipient == recipient {
            return True;
        }
    }
    root ++> Share(recipe_id=recipe_id, owner=owner, recipient=recipient, title=title, ingredients=ingredients, instructions=instructions);
    return True;
}

def:pub list_shared_recipes(username: str) -> list[Share] {
    result: list[Share] = [];
    for s in [root -->][?:Share] {
        if s.recipient == username {
            result.append(s);
        }
    }
    return result;
}

def:pub unshare_recipe(recipe_id: str, owner: str, recipient: str) -> bool {
    for s in [root -->][?:Share] {
        if s.recipe_id == recipe_id and s.owner == owner and s.recipient == recipient {
            del s;
            return True;
        }
    }
    return False;
}
