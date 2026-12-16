impl my_ingredients -> list[Ingredient] {
    return sorted([root --> [?:Ingredient]], key=lambda (i: Ingredient) -> str { i.name.lower() });
}

impl my_recipes -> list[Recipe] {
    return sorted([root --> [?:Recipe]], key=lambda (r: Recipe) -> str { r.name.lower() });
}

impl find_ingredient(id: str) -> Ingredient | None {
    for i in [root --> [?:Ingredient]] {
        if jid(i) == id {
            return i;
        }
    }
    return None;
}

impl find_ingredient_named(called: str) -> Ingredient | None {
    want = called.strip().lower();
    for i in [root --> [?:Ingredient]] {
        if i.name.strip().lower() == want {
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

impl find_recipe_named(called: str) -> Recipe | None {
    want = called.strip().lower();
    for r in [root --> [?:Recipe]] {
        if r.name.strip().lower() == want {
            return r;
        }
    }
    return None;
}
