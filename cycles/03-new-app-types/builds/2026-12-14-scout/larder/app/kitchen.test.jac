test "cost per batch adds nested recipes by the servings used" {
    flour = Ingredient(name="Flour", unit="g", price=0.002, allergens=["gluten"]);
    milk = Ingredient(name="Milk", unit="ml", price=0.001, allergens=["dairy"]);
    sauce = Recipe(name="Sauce", servings=4);
    sauce +>:UsesIngredient(qty=100.0):+> flour;
    sauce +>:UsesIngredient(qty=400.0):+> milk;
    dish = Recipe(name="Dish", servings=2);
    dish +>:UsesRecipe(qty=2.0):+> sauce;
    assert abs(batch_cost(sauce) - 0.6) < 1e-9;
    assert abs(batch_cost(dish) - 0.3) < 1e-9;
}

test "allergens are traced through every path" {
    flour = Ingredient(name="Flour", allergens=["gluten"]);
    egg = Ingredient(name="Egg", unit="piece", allergens=["egg"]);
    sauce = Recipe(name="Sauce");
    sauce +>:UsesIngredient(qty=1.0):+> flour;
    dough = Recipe(name="Dough");
    dough +>:UsesIngredient(qty=1.0):+> flour;
    dough +>:UsesIngredient(qty=1.0):+> egg;
    mid = Recipe(name="Mid");
    mid +>:UsesRecipe(qty=1.0):+> sauce;
    mid +>:UsesRecipe(qty=1.0):+> dough;
    top = Recipe(name="Top");
    top +>:UsesRecipe(qty=1.0):+> mid;
    seen = [f"{s.allergen}:{'>'.join(s.path)}:{s.ingredient}" for s in allergen_sources(top)];
    assert "gluten:Mid>Sauce:Flour" in seen;
    assert "gluten:Mid>Dough:Flour" in seen;
    assert "egg:Mid>Dough:Egg" in seen;
    assert len(seen) == 3;
}

test "a path is found down the uses, and none back up" {
    a = Recipe(name="A");
    b = Recipe(name="B");
    c = Recipe(name="C");
    a +>:UsesRecipe(qty=1.0):+> b;
    b +>:UsesRecipe(qty=1.0):+> c;
    assert [r.name for r in path_between(a, c)] == ["A", "B", "C"];
    assert path_between(c, a) == [];
    assert [r.name for r in path_between(b, b)] == ["B"];
}

test "users are found at every depth" {
    a = Recipe(name="A");
    b = Recipe(name="B");
    c = Recipe(name="C");
    a +>:UsesRecipe(qty=1.0):+> b;
    b +>:UsesRecipe(qty=1.0):+> c;
    users = users_of(c);
    assert [(u.name, u.direct) for u in users] == [("B", True), ("A", False)];
    assert users[1].path == ["A", "B", "C"];
}

test "amounts scale by servings and add up across nested recipes" {
    flour = Ingredient(name="Flour", price=0.002);
    egg = Ingredient(name="Egg", unit="piece", price=0.3);
    dough = Recipe(name="Dough", servings=4);
    dough +>:UsesIngredient(qty=400.0):+> flour;
    dough +>:UsesIngredient(qty=4.0):+> egg;
    pie = Recipe(name="Pie", servings=6);
    pie +>:UsesIngredient(qty=100.0):+> flour;
    pie +>:UsesRecipe(qty=2.0):+> dough;
    amounts: dict[str, float] = {};
    seen: dict[str, Ingredient] = {};
    add_amounts(pie, 3.0 / 6.0, amounts, seen);
    assert abs(amounts[jid(flour)] - 150.0) < 1e-9;
    assert abs(amounts[jid(egg)] - 1.0) < 1e-9;
}
