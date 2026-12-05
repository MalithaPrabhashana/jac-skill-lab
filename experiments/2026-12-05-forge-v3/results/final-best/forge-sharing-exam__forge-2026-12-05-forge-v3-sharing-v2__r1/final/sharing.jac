import from jaclang { JacRuntime as Jac }
import from uuid { UUID }
import from store { Recipe, Profile }

def find_root_by_username(username: str) -> Root | None {
    for r in allroots() {
        profiles = [r -->][?:Profile];
        if len(profiles) > 0 {
            if profiles[0].username == username { return r; }
        }
    }
    return None;
}

def:protect share_recipe(recipe_id: str, username: str) -> bool {
    recipe: Recipe | None = None;
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id {
            recipe = r;
            break;
        }
    }
    if recipe is None { return False; }

    target = find_root_by_username(username.strip());
    if target is None { return False; }

    Jac.allow_root(recipe, UUID(jid(target)), AccessLevel.READ);  # jac:ignore[E1053]
    return True;
}

def:protect unshare_recipe(recipe_id: str, username: str) -> bool {
    recipe: Recipe | None = None;
    for r in [root -->][?:Recipe] {
        if jid(r) == recipe_id {
            recipe = r;
            break;
        }
    }
    if recipe is None { return False; }

    target = find_root_by_username(username.strip());
    if target is None { return False; }

    Jac.disallow_root(recipe, UUID(jid(target)));  # jac:ignore[E1053]
    return True;
}

def:protect shared_with_me -> list[tuple[str, str, str, str]] {
    result: list[tuple[str, str, str, str]] = [];
    for r in allroots() {
        if jid(r) == jid(root) { continue; }

        for recipe in [r -->][?:Recipe] {
            result.append((jid(recipe), recipe.title, recipe.ingredients, recipe.instructions));
        }
    }
    return result;
}
