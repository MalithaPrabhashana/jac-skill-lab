impl my_ingredients -> list[Ingredient] {
    return [root --> [?:Ingredient]];
}

impl find_ingredient(id: str) -> Ingredient | None {
    for i in my_ingredients() {
        if jid(i) == id {
            return i;
        }
    }
    return None;
}

impl ingredient_named(name: str) -> Ingredient | None {
    key = name.strip().lower();
    for i in my_ingredients() {
        if i.name.lower() == key {
            return i;
        }
    }
    return None;
}

impl my_recipes -> list[Recipe] {
    return [root --> [?:Recipe]];
}

impl find_recipe(id: str) -> Recipe | None {
    for r in my_recipes() {
        if jid(r) == id {
            return r;
        }
    }
    return None;
}

impl recipe_named(name: str) -> Recipe | None {
    key = name.strip().lower();
    for r in my_recipes() {
        if r.name.lower() == key {
            return r;
        }
    }
    return None;
}

impl my_plan -> list[PlanEntry] {
    return [root --> [?:PlanEntry]];
}

impl find_entry(id: str) -> PlanEntry | None {
    for p in my_plan() {
        if jid(p) == id {
            return p;
        }
    }
    return None;
}
