test "a recipe inside a recipe adds its share of the cost" {
    flour = root ++> Ingredient(name="Test flour", unit="g", price=0.002, allergens=["gluten"]);
    dough = make_recipe(RecipeForm(name="Test dough", servings=4));
    pizza = make_recipe(RecipeForm(name="Test pizza", servings=2));
    add_use(dough, "ingredient", jid(flour), 500.0);
    add_use(pizza, "recipe", jid(dough), 2.0);
    assert abs(batch_cost(dough) - 1.0) < 1e-9;
    assert abs(batch_cost(pizza) - 0.5) < 1e-9;
    assert abs(per_serving(pizza) - 0.25) < 1e-9;
}

test "allergens are found at any depth, with the recipes that bring them in" {
    milk = root ++> Ingredient(name="Deep milk", unit="ml", price=0.001, allergens=["dairy"]);
    inner = make_recipe(RecipeForm(name="Deep inner", servings=1));
    middle = make_recipe(RecipeForm(name="Deep middle", servings=1));
    outer = make_recipe(RecipeForm(name="Deep outer", servings=1));
    add_use(inner, "ingredient", jid(milk), 10.0);
    add_use(middle, "recipe", jid(inner), 1.0);
    add_use(outer, "recipe", jid(middle), 1.0);
    found = allergens_of(outer);
    assert len(found) == 1;
    assert found[0].allergen == "dairy";
    assert found[0].sources[0].ingredient == "Deep milk";
    assert found[0].sources[0].path == ["Deep middle", "Deep inner"];
}

test "a use that would make a loop is refused and names the loop" {
    a = make_recipe(RecipeForm(name="Loop a", servings=1));
    b = make_recipe(RecipeForm(name="Loop b", servings=1));
    c = make_recipe(RecipeForm(name="Loop c", servings=1));
    add_use(a, "recipe", jid(b), 1.0);
    add_use(b, "recipe", jid(c), 1.0);
    said = "";
    try {
        add_use(c, "recipe", jid(a), 1.0);
    } except RemoteRejected as err {
        said = err.detail;
    }
    assert "Loop c → Loop a → Loop b → Loop c" in said;
    assert len([c ->:UsesRecipe:->]) == 0;
}

test "used in lists direct and indirect users" {
    base = make_recipe(RecipeForm(name="Used base", servings=1));
    mid = make_recipe(RecipeForm(name="Used mid", servings=1));
    top = make_recipe(RecipeForm(name="Used top", servings=1));
    add_use(mid, "recipe", jid(base), 1.0);
    add_use(top, "recipe", jid(mid), 1.0);
    refs = used_in(base);
    assert [(r.name, r.direct) for r in refs] == [("Used mid", True), ("Used top", False)];
}

test "shopping totals expand used recipes" {
    oil = root ++> Ingredient(name="Shop oil", unit="ml", price=0.01);
    dressing = make_recipe(RecipeForm(name="Shop dressing", servings=4));
    salad = make_recipe(RecipeForm(name="Shop salad", servings=2));
    add_use(dressing, "ingredient", jid(oil), 100.0);
    add_use(salad, "recipe", jid(dressing), 2.0);
    add_use(salad, "ingredient", jid(oil), 10.0);
    totals: dict[str, float] = {};
    ingredient_totals(salad, 2.0, totals);
    assert abs(totals[jid(oil)] - 120.0) < 1e-9;
}
