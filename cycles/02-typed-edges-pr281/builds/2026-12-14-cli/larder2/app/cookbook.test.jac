test "cost per serving adds up through recipes inside recipes" {
    flour = Ingredient(name="Flour", unit="g", price=0.002, allergens=["gluten"]);
    cheese = Ingredient(name="Cheese", unit="g", price=0.01, allergens=["dairy"]);
    dough = Recipe(name="Dough", servings=2);
    pizza = Recipe(name="Pizza", servings=4);
    dough +>:UsesIngredient(qty=500.0):+> flour;
    pizza +>:UsesRecipe(qty=2.0):+> dough;
    pizza +>:UsesIngredient(qty=100.0):+> cheese;
    memo: dict[str, float] = {};
    assert serving_cost(dough, memo) == 0.5;
    assert batch_cost(pizza, memo) == 2.0;
    assert serving_cost(pizza, memo) == 0.5;
}

test "allergens are found however deep, with the ingredients that bring them" {
    nuts = Ingredient(name="Almonds", unit="g", price=0.02, allergens=["nuts"]);
    egg = Ingredient(name="Egg", unit="piece", price=0.3, allergens=["egg"]);
    paste = Recipe(name="Almond paste", servings=1);
    filling = Recipe(name="Filling", servings=1);
    tart = Recipe(name="Tart", servings=8);
    paste +>:UsesIngredient(qty=50.0):+> nuts;
    filling +>:UsesRecipe(qty=1.0):+> paste;
    filling +>:UsesIngredient(qty=2.0):+> egg;
    tart +>:UsesRecipe(qty=1.0):+> filling;
    memo: dict[str, dict[str, list[str]]] = {};
    found = allergen_map(tart, memo);
    assert found["nuts"] == ["Almonds"];
    assert found["egg"] == ["Egg"];
    assert "gluten" not in found;
}

test "a use that would close a loop is named, and a fresh one is not" {
    a = Recipe(name="A");
    b = Recipe(name="B");
    c = Recipe(name="C");
    a +>:UsesRecipe:+> b;
    b +>:UsesRecipe:+> c;
    assert loop_through(c, a) == ["C", "A", "B", "C"];
    assert loop_through(a, a) == ["A", "A"];
    assert loop_through(a, c) == [];
}

test "used in finds every recipe above, directly or not" {
    sauce = Recipe(name="Sauce");
    lasagne = Recipe(name="Lasagne");
    feast = Recipe(name="Feast");
    lasagne +>:UsesRecipe:+> sauce;
    feast +>:UsesRecipe:+> lasagne;
    w = sauce spawn UsedInFinder(depth={jid(sauce): 0});
    assert [(u.name, u.depth, u.via) for u in w.found] == [
        ("Lasagne", 1, []),
        ("Feast", 2, ["Lasagne"]),
    ];
}
