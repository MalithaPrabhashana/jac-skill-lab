"""Recipes on each user's own root, shared with specific other users by username."""

import from jaclang { JacRuntime as Jac }
import from uuid { UUID }

node Recipe {
    has title: str,
        ingredients: str,
        instructions: str,
        shared_with: list[str] = [],
        share_copies: dict[str, str] = {},
        is_copy: bool = False;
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
        if n.is_copy {
            continue;
        }
        if jid(n) == recipe_id {
            return n;
        }
    }
    return None;
}

def find_my_recipe_any(recipe_id: str) -> Recipe | None {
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
    mine = [RecipeSummary(id=jid(n), title=n.title, owner="") for n in [root --> ][?:Recipe] if not n.is_copy];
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
    if clean_name in rec.share_copies {
        return True;
    }
    copy = root ++> Recipe(
        title=rec.title, ingredients=rec.ingredients, instructions=rec.instructions, is_copy=True
    );
    Jac.allow_root(copy, UUID(target_id), AccessLevel.READ);  # jac:ignore[E1053]
    rec.share_copies[clean_name] = jid(copy);
    if clean_name not in rec.shared_with {
        rec.shared_with.append(clean_name);
    }
    return True;
}

def:protect unshare_recipe(recipe_id: str, username: str) -> bool {
    rec = find_my_recipe(recipe_id);
    if rec is None {
        return False;
    }
    clean_name = username.strip();
    copy_id = rec.share_copies.get(clean_name);
    if copy_id is not None {
        copy = find_my_recipe_any(copy_id);
        target_id = find_root_id_by_username(username);
        if copy is not None and target_id is not None {
            Jac.disallow_root(copy, UUID(target_id));  # jac:ignore[E1053]
        }
        del rec.share_copies[clean_name];
    }
    if clean_name in rec.shared_with {
        rec.shared_with.remove(clean_name);
    }
    return True;
}
