impl find_ingredient(id: str) -> Ingredient | None {
    for i in [root --> [?:Ingredient]] {
        if jid(i) == id {
            return i;
        }
    }
    return None;
}

impl find_recipe(id: str) -> Recipe | None {
    for r in [root --> [?:Recipe]] {
        if jid(r) == id {
            return r;
        }
    }
    return None;
}

impl ingredient_named(called: str) -> Ingredient | None {
    key = called.strip().lower();
    for i in [root --> [?:Ingredient]] {
        if i.name.strip().lower() == key {
            return i;
        }
    }
    return None;
}

impl recipe_named(called: str) -> Recipe | None {
    key = called.strip().lower();
    for r in [root --> [?:Recipe]] {
        if r.name.strip().lower() == key {
            return r;
        }
    }
    return None;
}
