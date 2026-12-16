test "cost per serving follows used recipes however deep" {
    milk = Ingredient(name="Milk", unit="ml", price=0.002, allergens=["dairy"]);
    flour = Ingredient(name="Flour", unit="g", price=0.001, allergens=["gluten"]);
    sauce = Recipe(name="Sauce", servings=4);
    sauce +>:UsesIngredient(qty=400.0):+> milk;
    sauce +>:UsesIngredient(qty=40.0):+> flour;
    dish = Recipe(name="Dish", servings=2);
    dish +>:UsesRecipe(qty=2.0):+> sauce;
    party = Recipe(name="Party", servings=10);
    party +>:UsesRecipe(qty=4.0):+> dish;
    assert round(cost_of(sauce), 4) == 0.84;
    assert round(cost_of(dish), 4) == 0.42;
    assert round(cost_of(party), 4) == 0.84;
    assert round(per_serving(party, cost_of(party)), 4) == 0.084;
}

test "allergens are found at any depth, with their paths" {
    egg = Ingredient(name="Egg", unit="piece", price=0.3, allergens=["egg"]);
    dough = Recipe(name="Dough", servings=4);
    dough +>:UsesIngredient(qty=2.0):+> egg;
    pie = Recipe(name="Pie", servings=6);
    pie +>:UsesRecipe(qty=4.0):+> dough;
    assert allergens_of(pie) == ["egg"];
    assert allergen_paths(pie, [])["egg"] == [["Dough", "Egg"]];
}

test "a use that would make a loop names the recipes in it" {
    a = Recipe(name="A", servings=1);
    b = Recipe(name="B", servings=1);
    c = Recipe(name="C", servings=1);
    a +>:UsesRecipe(qty=1.0):+> b;
    b +>:UsesRecipe(qty=1.0):+> c;
    assert loop_if_used(c, a) == ["C", "A", "B", "C"];
    assert loop_if_used(a, a) == ["A", "A"];
    assert loop_if_used(a, c) == [];
}

test "used in lists every recipe above, directly or not" {
    a = Recipe(name="A", servings=1);
    b = Recipe(name="B", servings=1);
    c = Recipe(name="C", servings=1);
    a +>:UsesRecipe(qty=1.0):+> b;
    b +>:UsesRecipe(qty=1.0):+> c;
    assert [u.name for (u, trail) in users_of(c)] == ["B", "A"];
}

test "needs add up per ingredient across used recipes" {
    flour = Ingredient(name="Flour", unit="g", price=0.001);
    dough = Recipe(name="Dough", servings=4);
    dough +>:UsesIngredient(qty=400.0):+> flour;
    pizza = Recipe(name="Pizza", servings=2);
    pizza +>:UsesRecipe(qty=2.0):+> dough;
    pizza +>:UsesIngredient(qty=20.0):+> flour;
    into: dict[str, Need] = {};
    needs_of(pizza, 4.0, into, set());
    assert len(into) == 1;
    assert round(into[jid(flour)].qty, 4) == 440.0;
}
