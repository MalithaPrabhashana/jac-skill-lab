node Recipe {
    has title: str,
        owner: str,
        ingredients: list[str] = [],
        instructions: str = "",
        shared_with: list[str] = [];
}

def:protect add_recipe(title: str, ingredients: list[str], instructions: str, username: str) -> Recipe | None {
    if not title.strip() { return None; }
    recipe = root ++> Recipe(
        title=title.strip(),
        ingredients=ingredients,
        instructions=instructions,
        owner=username,
        shared_with=[]
    );
    return recipe;
}

def:protect list_recipes(username: str) -> list[Recipe] {
    result: list[Recipe] = [];
    for r in [root -->][?:Recipe] {
        if r.owner == username or username in r.shared_with {
            result.append(r);
        }
    }
    return result;
}

def:protect get_recipe(recipe_id: str, username: str) -> Recipe | None {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id and (r.owner == username or username in r.shared_with) {
            return r;
        }
    }
    return None;
}

def:protect update_recipe(recipe_id: str, title: str, ingredients: list[str], instructions: str, username: str) -> bool {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id and r.owner == username {
            r.title = title.strip();
            r.ingredients = ingredients;
            r.instructions = instructions;
            return True;
        }
    }
    return False;
}

def:protect delete_recipe(recipe_id: str, username: str) -> bool {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id and r.owner == username {
            del r;
            return True;
        }
    }
    return False;
}

def:protect share_recipe(recipe_id: str, target_username: str, username: str) -> bool {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id and r.owner == username {
            if target_username not in r.shared_with {
                r.shared_with.append(target_username);
            }
            return True;
        }
    }
    return False;
}

def:protect unshare_recipe(recipe_id: str, target_username: str, username: str) -> bool {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id and r.owner == username {
            if target_username in r.shared_with {
                r.shared_with.remove(target_username);
            }
            return True;
        }
    }
    return False;
}

def:pub list_all_usernames -> list[str] {
    users: set[str] = set();
    for r in [root -->][?:Recipe] {
        users.add(r.owner);
        for u in r.shared_with {
            users.add(u);
        }
    }
    return sorted(list(users));
}

async def:protect search_usernames(query: str) -> list[str] {
    all_users = await list_all_usernames();
    return [u for u in all_users if query.lower() in u.lower() and u != ""];
}
