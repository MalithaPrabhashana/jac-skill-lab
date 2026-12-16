test "cost per serving goes through used recipes" {
    flour = Ingredient(name="flour", unit="g", price=0.002, allergens=["gluten"]);
    tomato = Ingredient(name="tomato", unit="piece", price=0.5);
    dough = Recipe(name="dough", servings=2);
    dough +>:UsesIngredient(qty=500.0):+> flour;
    sauce = Recipe(name="sauce", servings=4);
    sauce +>:UsesIngredient(qty=8.0):+> tomato;
    pizza = Recipe(name="pizza", servings=2);
    pizza +>:UsesRecipe(qty=2.0):+> dough;
    pizza +>:UsesRecipe(qty=1.0):+> sauce;
    assert abs(batch_cost(dough, {}) - 1.0) < 1e-9;
    assert abs(cost_per_serving(sauce) - 1.0) < 1e-9;
    assert abs(cost_per_serving(pizza) - 1.0) < 1e-9;
}

test "a use that would make a recipe contain itself is a loop, named in order" {
    a = Recipe(name="a", servings=1);
    b = Recipe(name="b", servings=1);
    c = Recipe(name="c", servings=1);
    a +>:UsesRecipe(qty=1.0):+> b;
    b +>:UsesRecipe(qty=1.0):+> c;
    assert loop_if_used(c, a) == ["c", "a", "b", "c"];
    assert loop_if_used(a, a) == ["a", "a"];
    assert loop_if_used(a, c) == [];
}

test "allergens are found at any depth with the used recipe that brings them" {
    egg = Ingredient(name="egg", unit="piece", price=0.3, allergens=["egg"]);
    milk = Ingredient(name="milk", unit="ml", price=0.001, allergens=["dairy"]);
    custard = Recipe(name="custard", servings=4);
    custard +>:UsesIngredient(qty=2.0):+> egg;
    filling = Recipe(name="filling", servings=4);
    filling +>:UsesRecipe(qty=4.0):+> custard;
    tart = Recipe(name="tart", servings=8);
    tart +>:UsesRecipe(qty=4.0):+> filling;
    tart +>:UsesIngredient(qty=100.0):+> milk;
    info = allergen_info(tart);
    assert [i.allergen for i in info] == ["dairy", "egg"];
    assert info[0].in_own and info[0].via == [];
    assert not info[1].in_own and info[1].via == ["filling"];
    assert info[1].sources[0].path == ["filling", "custard"];
}

test "used in lists direct and indirect users once each" {
    base = Recipe(name="base", servings=1);
    mid = Recipe(name="mid", servings=1);
    top = Recipe(name="top", servings=1);
    other = Recipe(name="other", servings=1);
    mid +>:UsesRecipe(qty=1.0):+> base;
    top +>:UsesRecipe(qty=1.0):+> mid;
    top +>:UsesRecipe(qty=1.0):+> base;
    other +>:UsesRecipe(qty=1.0):+> top;
    refs = used_in(base);
    assert [(r.name, r.direct) for r in refs] == [("mid", True), ("top", True), ("other", False)];
}

test "the shopping list expands used recipes and adds quantities up per ingredient" {
    flour = root ++> Ingredient(name="flour", unit="g", price=0.002, allergens=["gluten"]);
    oil = root ++> Ingredient(name="oil", unit="ml", price=0.01);
    unused = root ++> Ingredient(name="saffron", unit="g", price=5.0);
    dough = root ++> Recipe(name="dough", servings=2);
    dough +>:UsesIngredient(qty=500.0):+> flour;
    dough +>:UsesIngredient(qty=20.0):+> oil;
    pizza = root ++> Recipe(name="pizza", servings=2);
    pizza +>:UsesRecipe(qty=2.0):+> dough;
    pizza +>:UsesIngredient(qty=100.0):+> flour;
    monday = root ++> PlanEntry(day="Monday", servings=4);
    monday +>:Planned:+> pizza;
    tuesday = root ++> PlanEntry(day="Tuesday", servings=1);
    tuesday +>:Planned:+> dough;
    got = shopping();
    by_name = {x.name: x for x in got.lines};
    assert got.meals == 2;
    assert "saffron" not in by_name and jid(unused) != "";
    assert abs(by_name["flour"].qty - 1450.0) < 1e-9;
    assert abs(by_name["oil"].qty - 50.0) < 1e-9;
    assert sorted(by_name["flour"].dishes) == ["dough", "pizza"];
    assert abs(got.total - (1450.0 * 0.002 + 50.0 * 0.01)) < 1e-9;
    assert [p.day for p in plan_items()] == ["Monday", "Tuesday"];
}
