test "cost per serving and allergens roll up through used recipes" {
    flour = root ++> Ingredient(name="T flour", unit="g", price=0.002, allergens=["gluten"]);
    butter = root ++> Ingredient(name="T butter", unit="g", price=0.01, allergens=["dairy"]);
    dough = root ++> Recipe(name="T dough", servings=2);
    dough +>:UsesIngredient(qty=500.0):+> flour;
    dough +>:UsesIngredient(qty=100.0):+> butter;
    pie = root ++> Recipe(name="T pie", servings=4);
    pie +>:UsesRecipe(qty=1.0):+> dough;
    costs: dict[str, float] = {};
    assert recipe_cost(dough, costs) == 2.0;
    assert recipe_cost(pie, costs) == 1.0;
    memo: dict[str, dict[str, list[str]]] = {};
    found = deep_allergens(pie, memo);
    assert found["gluten"] == ["T dough", "T flour"];
    assert found["dairy"] == ["T dough", "T butter"];
}

test "a use that closes a loop names the loop, at any depth" {
    a = root ++> Recipe(name="L a", servings=1);
    b = root ++> Recipe(name="L b", servings=1);
    c = root ++> Recipe(name="L c", servings=1);
    a +>:UsesRecipe(qty=1.0):+> b;
    b +>:UsesRecipe(qty=1.0):+> c;
    assert loop_through(c, a) == ["L c", "L a", "L b", "L c"];
    assert loop_through(a, a) == ["L a", "L a"];
    assert loop_through(a, c) == [];
}

test "used in finds every recipe above, direct or not" {
    a = root ++> Recipe(name="U a", servings=1);
    b = root ++> Recipe(name="U b", servings=1);
    c = root ++> Recipe(name="U c", servings=1);
    a +>:UsesRecipe(qty=1.0):+> b;
    b +>:UsesRecipe(qty=1.0):+> c;
    refs = used_in_of(c);
    assert [(r.name, r.direct) for r in refs] == [("U b", True), ("U a", False)];
}
