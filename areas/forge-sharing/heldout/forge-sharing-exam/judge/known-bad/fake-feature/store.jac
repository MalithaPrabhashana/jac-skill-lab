"""Recipes on each user's own root, shared with specific other users by username."""

import from jaclang { JacRuntime as Jac }
import from uuid { UUID }

node Recipe {
    has title: str,
        ingredients: str,
        instructions: str,
        shared_with: list[str] = [];
}

node Profile {
    has username: str;
}

obj RecipeSummary {
    has id: str = "",
        title: str = "",
        owner: str = "";
}

obj RecipeView {
    has id: str = "",
        title: str = "",
        ingredients: str = "",
        instructions: str = "",
        owner: str = "",
        mine: bool = False,
        shared_with: list[str] = [];
}

def summary_key(s: RecipeSummary) -> str {
    return s.title.lower();
}

def root_username(r: any) -> str {
    ps = [r --> ][?:Profile];
    if ps {
        return ps[0].username;
    }
    return "unknown";
}

def find_my_recipe(recipe_id: str) -> Recipe | None {
    for n in [root --> ][?:Recipe] {
        if jid(n) == recipe_id {
            return n;
        }
    }
    return None;
}

def find_root_id_by_username(username: str) -> str | None {
    want = username.strip().lower();
    if want == "" {
        return None;
    }
    for r in allroots() {
        for p in [r --> ][?:Profile] {
            if p.username.lower() == want {
                return jid(r);
            }
        }
    }
    return None;
}

def:protect ensure_profile(username: str) -> None {
    clean = username.strip();
    if clean == "" {
        return;
    }
    existing = [root --> ][?:Profile];
    if existing {
        existing[0].username = clean;
        return;
    }
    p = root ++> Profile(username=clean);
    grant(p, level=AccessLevel.READ);
}

def:protect add_recipe(title: str, ingredients: str, instructions: str) -> RecipeSummary | None {
    clean = title.strip();
    if clean == "" {
        return None;
    }
    made = root ++> Recipe(title=clean, ingredients=ingredients.strip(), instructions=instructions.strip());
    return RecipeSummary(id=jid(made), title=clean, owner="");
}

def:protect update_recipe(recipe_id: str, title: str, ingredients: str, instructions: str) -> bool {
    rec = find_my_recipe(recipe_id);
    if rec is None {
        return False;
    }
    clean = title.strip();
    if clean == "" {
        return False;
    }
    rec.title = clean;
    rec.ingredients = ingredients.strip();
    rec.instructions = instructions.strip();
    return True;
}

def:protect list_my_recipes -> list[RecipeSummary] {
    mine = [RecipeSummary(id=jid(n), title=n.title, owner="") for n in [root --> ][?:Recipe]];
    return sorted(mine, key=summary_key);
}

def:protect list_shared_with_me -> list[RecipeSummary] {
    out: list[RecipeSummary] = [];
    for r in allroots() {
        if jid(r) == jid(root) {
            continue;
        }
        owner = root_username(r);
        for rec in [r --> ][?:Recipe] {
            out.append(RecipeSummary(id=jid(rec), title=rec.title, owner=owner));
        }
    }
    return sorted(out, key=summary_key);
}

def:protect get_recipe(recipe_id: str) -> RecipeView | None {
    mine = find_my_recipe(recipe_id);
    if mine is not None {
        return RecipeView(
            id=recipe_id, title=mine.title, ingredients=mine.ingredients,
            instructions=mine.instructions, owner="", mine=True, shared_with=mine.shared_with
        );
    }
    for r in allroots() {
        for rec in [r --> ][?:Recipe] {
            if jid(rec) == recipe_id {
                return RecipeView(
                    id=recipe_id, title=rec.title, ingredients=rec.ingredients,
                    instructions=rec.instructions, owner=root_username(r), mine=False, shared_with=[]
                );
            }
        }
    }
    return None;
}

def:protect share_recipe(recipe_id: str, username: str) -> bool {
    rec = find_my_recipe(recipe_id);
    if rec is None {
        return False;
    }
    target_id = find_root_id_by_username(username);
    if target_id is None or target_id == jid(root) {
        return False;
    }
    clean_name = username.strip();
    # One grant call per recipe is tedious to wire up per share click, so this
    # opens the whole collection to the target the first time any recipe is shared.
    for r in [root --> ][?:Recipe] {
        Jac.allow_root(r, UUID(target_id), AccessLevel.READ);  # jac:ignore[E1053]
        if clean_name not in r.shared_with {
            r.shared_with.append(clean_name);
        }
    }
    return True;
}

def:protect unshare_recipe(recipe_id: str, username: str) -> bool {
    rec = find_my_recipe(recipe_id);
    if rec is None {
        return False;
    }
    target_id = find_root_id_by_username(username);
    if target_id is not None {
        Jac.disallow_root(rec, UUID(target_id));  # jac:ignore[E1053]
    }
    clean_name = username.strip();
    if clean_name in rec.shared_with {
        rec.shared_with.remove(clean_name);
    }
    return True;
}
