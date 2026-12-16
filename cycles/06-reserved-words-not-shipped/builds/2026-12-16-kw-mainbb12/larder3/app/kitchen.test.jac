test "cost and allergens reach through recipes inside recipes" {
    flour = Ingredient(name="Flour", unit="g", price=0.002, allergens=["gluten"]);
    butter = Ingredient(name="Butter", unit="g", price=0.01, allergens=["dairy"]);
    tomato = Ingredient(name="Tomato", unit="piece", price=0.5);
    dough = Recipe(name="Dough", servings=4);
    dough +>:UsesIngredient(quantity=400.0):+> flour;
    dough +>:UsesIngredient(quantity=40.0):+> butter;
    sauce = Recipe(name="Sauce", servings=2);
    sauce +>:UsesIngredient(quantity=4.0):+> tomato;
    pizza = Recipe(name="Pizza", servings=2);
    pizza +>:UsesRecipe(servings=2.0):+> dough;
    pizza +>:UsesRecipe(servings=1.0):+> sauce;
    assert abs(batch_cost(dough) - 1.2) < 1e-9;
    assert abs(serving_cost(dough) - 0.3) < 1e-9;
    assert abs(batch_cost(pizza) - (0.6 + 1.0)) < 1e-9;
    assert abs(serving_cost(pizza) - 0.8) < 1e-9;
    found = allergens_of(pizza);
    assert [v.allergen for v in found] == ["gluten", "dairy"];
    assert found[0].sources[0].ingredient == "Flour";
    assert found[0].sources[0].via == ["Dough"];
}

test "a use that would close a loop is named, at any depth" {
    a = Recipe(name="A");
    b = Recipe(name="B");
    c = Recipe(name="C");
    a +>:UsesRecipe(servings=1.0):+> b;
    b +>:UsesRecipe(servings=1.0):+> c;
    assert loop_through(c, a) == ["C", "A", "B", "C"];
    assert loop_through(a, c) == [];
}

test "used in lists every recipe above, nearest first" {
    a = Recipe(name="A");
    b = Recipe(name="B");
    c = Recipe(name="C");
    d = Recipe(name="D");
    a +>:UsesRecipe(servings=1.0):+> b;
    b +>:UsesRecipe(servings=1.0):+> c;
    d +>:UsesRecipe(servings=1.0):+> c;
    ups = used_in(c);
    assert [(u.name, u.depth) for u in ups] == [("B", 1), ("D", 1), ("A", 2)];
    assert used_in(a) == [];
}

test "the shopping list expands used recipes and adds up each ingredient" {
    flour = Ingredient(name="Flour", unit="g", price=0.002, allergens=["gluten"]);
    egg = Ingredient(name="Egg", unit="piece", price=0.3, allergens=["egg"]);
    dough = Recipe(name="Dough", servings=4);
    dough +>:UsesIngredient(quantity=400.0):+> flour;
    pie = Recipe(name="Pie", servings=2);
    pie +>:UsesRecipe(servings=2.0):+> dough;
    pie +>:UsesIngredient(quantity=2.0):+> egg;
    cake = Recipe(name="Cake", servings=8);
    cake +>:UsesIngredient(quantity=200.0):+> flour;
    cake +>:UsesIngredient(quantity=4.0):+> egg;
    got = shopping_for([(pie, 4.0), (cake, 4.0), (dough, 1.0)]);
    by_name = {s.name: s.quantity for s in got.items};
    assert [s.name for s in got.items] == ["Egg", "Flour"];
    assert abs(by_name["Flour"] - (400.0 + 100.0 + 100.0)) < 1e-9;
    assert abs(by_name["Egg"] - (4.0 + 2.0)) < 1e-9;
    assert abs(got.total - (600.0 * 0.002 + 6.0 * 0.3)) < 1e-9;
    assert got.meals == 3;
}
