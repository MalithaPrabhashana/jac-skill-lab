test "cost and allergens reach through nested recipes" {
    flour = root ++> Ingredient(name="Flour T", unit="g", price=0.002, allergens=["gluten"]);
    nuts = root ++> Ingredient(name="Pine nuts T", unit="g", price=0.05, allergens=["nuts"]);
    oil = root ++> Ingredient(name="Oil T", unit="ml", price=0.01, allergens=[]);
    dough = root ++> Recipe(name="Dough T", servings=2);
    pesto = root ++> Recipe(name="Pesto T", servings=4);
    base = root ++> Recipe(name="Nut base T", servings=1);
    pizza = root ++> Recipe(name="Pizza T", servings=2);
    dough +>:UsesIngredient(qty=500.0):+> flour;
    base +>:UsesIngredient(qty=40.0):+> nuts;
    pesto +>:UsesRecipe(servings=1.0):+> base;
    pesto +>:UsesIngredient(qty=100.0):+> oil;
    pizza +>:UsesRecipe(servings=2.0):+> dough;
    pizza +>:UsesRecipe(servings=1.0):+> pesto;
    costs: dict[str, float] = {};
    assert abs(serving_cost(dough, costs) - 0.5) < 0.000001;
    assert abs(serving_cost(pesto, costs) - 0.75) < 0.000001;
    assert abs(total_cost(pizza, costs) - 1.75) < 0.000001;
    traces = trace_allergens(pizza);
    assert [t.allergen for t in traces] == ["gluten", "nuts"];
    nut_trace = traces[1];
    assert nut_trace.sources[0].name == "Pesto T";
    assert nut_trace.sources[0].path == ["Pesto T", "Nut base T", "Pine nuts T"];
    assert nut_trace.sources[0].ingredients == ["Pine nuts T"];
}

test "a use that would loop names the recipes in the loop" {
    a = root ++> Recipe(name="A loop", servings=1);
    b = root ++> Recipe(name="B loop", servings=1);
    c = root ++> Recipe(name="C loop", servings=1);
    a +>:UsesRecipe(servings=1.0):+> b;
    b +>:UsesRecipe(servings=1.0):+> c;
    assert loop_if_used(c, a) == ["C loop", "A loop", "B loop", "C loop"];
    assert loop_if_used(a, a) == ["A loop", "A loop"];
    assert loop_if_used(a, c) == [];
}

test "used in lists every recipe above, with its depth" {
    x = root ++> Recipe(name="X up", servings=1);
    y = root ++> Recipe(name="Y up", servings=1);
    z = root ++> Recipe(name="Z up", servings=1);
    y +>:UsesRecipe(servings=1.0):+> x;
    z +>:UsesRecipe(servings=1.0):+> y;
    z +>:UsesRecipe(servings=1.0):+> x;
    found = used_in(x);
    assert sorted([u.name for u in found]) == ["Y up", "Z up"];
    assert [u.depth for u in found if u.name == "Z up"] == [1];
}
