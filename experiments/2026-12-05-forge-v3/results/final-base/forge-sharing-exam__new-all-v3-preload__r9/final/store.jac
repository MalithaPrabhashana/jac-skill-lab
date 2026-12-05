node User { has username: str; }
node Recipe { has title: str; has ingredients: list[str]; has instructions: str; }
node Users { }
edge SharedWith: Recipe --> User { }

def:protect get_or_create_user() -> User {
    users_list: list[User] = [root -->][?:User];
    if len(users_list) > 0 {
        return users_list[0];
    }

    users_nodes: list[Users] = [root -->][?:Users];
    if len(users_nodes) == 0 {
        root ++> Users();
        users_nodes = [root -->][?:Users];
    }

    users_node = users_nodes[0];
    user: User | None = None;
    user = root ++> User(username="");
    users_node ++> user;
    return user;
}

def:protect set_user_username(username: str) {
    user = get_or_create_user();
    user.username = username;
}

def:protect get_username() -> str {
    user = get_or_create_user();
    return user.username;
}

def:protect add_recipe(title: str, ingredients: list[str], instructions: str) -> Recipe {
    user = get_or_create_user();
    return user ++> Recipe(title=title, ingredients=ingredients, instructions=instructions);
}

def:protect list_own_recipes() -> list[Recipe] {
    user = get_or_create_user();
    return [user -->][?:Recipe];
}

def:protect get_recipe(recipe_id: str) -> Recipe | None {
    user = get_or_create_user();
    for r in [user -->][?:Recipe] {
        if jid(r) == recipe_id {
            return r;
        }
    }
    return None;
}

def:protect update_recipe(recipe_id: str, title: str, ingredients: list[str], instructions: str) -> bool {
    recipe = get_recipe(recipe_id);
    if recipe is None { return False; }
    recipe.title = title;
    recipe.ingredients = ingredients;
    recipe.instructions = instructions;
    return True;
}

def:protect delete_recipe(recipe_id: str) -> bool {
    recipe = get_recipe(recipe_id);
    if recipe is None { return False; }
    del recipe;
    return True;
}

def find_user_by_username(username: str) -> User | None {
    users_nodes: list[Users] = [root -->][?:Users];
    if len(users_nodes) == 0 { return None; }
    users_node = users_nodes[0];
    for u in [users_node -->][?:User] {
        if u.username == username {
            return u;
        }
    }
    return None;
}

def:protect share_recipe(recipe_id: str, target_username: str) -> bool {
    recipe = get_recipe(recipe_id);
    if recipe is None { return False; }

    target_user = find_user_by_username(target_username);
    if target_user is None { return False; }

    existing_shares: list[any] = [edge recipe ->:SharedWith:->target_user];
    if len(existing_shares) == 0 {
        recipe +>:SharedWith:+> target_user;
    }
    return True;
}

def:protect unshare_recipe(recipe_id: str, target_username: str) -> bool {
    recipe = get_recipe(recipe_id);
    if recipe is None { return False; }

    target_user = find_user_by_username(target_username);
    if target_user is None { return False; }

    del [edge recipe ->:SharedWith:->target_user];
    return True;
}

def:protect list_shared_with(recipe_id: str) -> list[str] {
    recipe = get_recipe(recipe_id);
    if recipe is None { return []; }
    shared_users: list[User] = [recipe -->][?:User];
    return [u.username for u in shared_users];
}

def:protect list_all_recipes() -> list[Recipe] {
    user = get_or_create_user();

    owned = [user -->][?:Recipe];
    shared = [user <-:SharedWith:<-];

    all_recipes: list[Recipe] = [];
    all_recipes.extend(owned);
    all_recipes.extend(shared);
    return all_recipes;
}

def:protect get_recipe_owner(recipe_id: str) -> str {
    users_nodes: list[Users] = [root -->][?:Users];
    if len(users_nodes) == 0 { return ""; }
    users_node = users_nodes[0];

    for u in [users_node -->][?:User] {
        for r in [u -->][?:Recipe] {
            if jid(r) == recipe_id {
                return u.username;
            }
        }
    }
    return "";
}

def:protect is_recipe_owned_by_me(recipe_id: str) -> bool {
    recipe = get_recipe(recipe_id);
    return recipe is not None;
}