test "a cost rolls up through recipes used inside recipes" {
    flour = Ingredient(name="Flour", unit="g", price=0.002, allergens=["gluten"]);
    egg = Ingredient(name="Egg", unit="piece", price=0.3, allergens=["egg"]);
    cheese = Ingredient(name="Cheese", unit="g", price=0.012, allergens=["dairy"]);
    dough = Recipe(name="Dough", servings=4);
    pizza = Recipe(name="Pizza", servings=2);
    dough +>:UsesIngredient(qty=500.0):+> flour;
    dough +>:UsesIngredient(qty=2.0):+> egg;
    pizza +>:UsesRecipe(qty=2.0):+> dough;
    pizza +>:UsesIngredient(qty=125.0):+> cheese;
    assert abs(total_cost(dough, set()) - 1.6) < 1e-9;
    assert abs(serving_cost(dough) - 0.4) < 1e-9;
    assert abs(total_cost(pizza, set()) - 2.3) < 1e-9;
    assert abs(serving_cost(pizza) - 1.15) < 1e-9;
}

test "allergens are found at any depth, with the path that brings each in" {
    flour = Ingredient(name="Flour", unit="g", price=0.0, allergens=["gluten"]);
    butter = Ingredient(name="Butter", unit="g", price=0.0, allergens=["dairy"]);
    roux = Recipe(name="Roux", servings=1);
    sauce = Recipe(name="Sauce", servings=1);
    lasagne = Recipe(name="Lasagne", servings=4);
    roux +>:UsesIngredient(qty=10.0):+> flour;
    roux +>:UsesIngredient(qty=10.0):+> butter;
    sauce +>:UsesRecipe(qty=1.0):+> roux;
    lasagne +>:UsesRecipe(qty=1.0):+> sauce;
    lasagne +>:UsesIngredient(qty=5.0):+> butter;
    into: dict[str, list[list[str]]] = {};
    allergen_paths(lasagne, [], set(), into);
    assert into["gluten"] == [["Sauce", "Roux", "Flour"]];
    assert ["Butter"] in into["dairy"] and ["Sauce", "Roux", "Butter"] in into["dairy"];
    assert allergens_of(lasagne) == ["gluten", "dairy"];
}

test "a use that would make a recipe contain itself names the loop" {
    a = Recipe(name="A", servings=1);
    b = Recipe(name="B", servings=1);
    c = Recipe(name="C", servings=1);
    a +>:UsesRecipe(qty=1.0):+> b;
    b +>:UsesRecipe(qty=1.0):+> c;
    assert loop_if_used(c, a) == ["C", "A", "B", "C"];
    assert loop_if_used(a, a) == ["A", "A"];
    assert loop_if_used(a, c) == [];
}

test "used in finds every recipe above, directly or through another" {
    base = Recipe(name="Stock", servings=1);
    soup = Recipe(name="Soup", servings=1);
    stew = Recipe(name="Stew", servings=1);
    feast = Recipe(name="Feast", servings=1);
    soup +>:UsesRecipe(qty=1.0):+> base;
    stew +>:UsesRecipe(qty=1.0):+> base;
    feast +>:UsesRecipe(qty=1.0):+> soup;
    feast +>:UsesRecipe(qty=1.0):+> stew;
    w = users_of(base);
    assert sorted([r.name for r in w.found]) == ["Feast", "Soup", "Stew"];
    assert w.via[jid(soup)] == "Stock";
    assert w.via[jid(feast)] in ["Soup", "Stew"];
}

test "names are cleaned and quantities checked" {
    assert clean_name("  Tomato   sauce ", "recipe") == "Tomato sauce";
    try {
        check_qty(0.0);
        assert False, "zero was taken";
    } except RemoteRejected {
        assert True;
    }
    assert clean_steps(["  Mix  well ", "", "  "]) == ["Mix well"];
}

test "a shopping expansion scales each recipe used, however deep, and adds up per ingredient" {
    flour = Ingredient(name="Flour", unit="g", price=0.002);
    butter = Ingredient(name="Butter", unit="g", price=0.01);
    pastry = Recipe(name="Pastry", servings=4);
    pie = Recipe(name="Pie", servings=2);
    pastry +>:UsesIngredient(qty=200.0):+> flour;
    pastry +>:UsesIngredient(qty=100.0):+> butter;
    pie +>:UsesRecipe(qty=2.0):+> pastry;
    pie +>:UsesIngredient(qty=50.0):+> butter;
    into: dict[str, float] = {};
    expand(pie, 4.0, set(), into);
    assert abs(into[jid(flour)] - 200.0) < 1e-9;
    assert abs(into[jid(butter)] - 200.0) < 1e-9;
}
