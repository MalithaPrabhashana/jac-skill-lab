node Recipe {
    has title: str,
        ingredients: str,
        instructions: str;
}

glob recipe_shares: dict[str, list[dict[str, str]]] = {};

def:protect add_recipe(title: str, ingredients: str, instructions: str) -> Recipe {
    return root ++> Recipe(title=title, ingredients=ingredients, instructions=instructions);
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

def:protect get_recipe(recipe_id: str) -> Recipe | None {
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id {
            return r;
        }
    }
    return None;
}

def:protect share_recipe(username: str, recipe_id: str, recipient_username: str) -> bool {
    recipe: Recipe | None = get_recipe(recipe_id);
    if recipe is None {
        return False;
    }

    if username not in recipe_shares {
        recipe_shares[username] = [];
    }

    for share in recipe_shares[username] {
        if share["recipe_id"] == recipe_id and share["shared_with"] == recipient_username {
            return False;
        }
    }

    recipe_shares[username].append({
        "recipe_id": recipe_id,
        "shared_with": recipient_username,
        "title": recipe.title,
        "ingredients": recipe.ingredients,
        "instructions": recipe.instructions
    });
    return True;
}

def:protect unshare_recipe(username: str, recipe_id: str, recipient_username: str) -> bool {
    if username not in recipe_shares {
        return False;
    }

    for i in range(len(recipe_shares[username])) {
        share = recipe_shares[username][i];
        if share["recipe_id"] == recipe_id and share["shared_with"] == recipient_username {
            recipe_shares[username].pop(i);
            return True;
        }
    }
    return False;
}

def:protect get_shared_with_me(username: str) -> list[dict[str, str]] {
    result: list[dict[str, str]] = [];
    for owner in recipe_shares {
        for share in recipe_shares[owner] {
            if share["shared_with"] == username {
                share_data: dict[str, str] = {
                    "recipe_id": share["recipe_id"],
                    "shared_with": share["shared_with"],
                    "title": share["title"],
                    "ingredients": share["ingredients"],
                    "instructions": share["instructions"],
                    "owner": owner
                };
                result.append(share_data);
            }
        }
    }
    return result;
}

def:protect can_access_shared_recipe(owner_username: str, recipe_id: str, viewer_username: str) -> bool {
    if owner_username == viewer_username {
        return True;
    }

    if owner_username in recipe_shares {
        for share in recipe_shares[owner_username] {
            if share["recipe_id"] == recipe_id and share["shared_with"] == viewer_username {
                return True;
            }
        }
    }
    return False;
}

def:protect get_shared_recipe_info(owner_username: str, recipe_id: str, viewer_username: str) -> dict[str, str] | None {
    if not can_access_shared_recipe(owner_username, recipe_id, viewer_username) {
        return None;
    }

    if owner_username in recipe_shares {
        for share in recipe_shares[owner_username] {
            if share["recipe_id"] == recipe_id {
                return share;
            }
        }
    }
    return None;
}
