test "cost per serving adds used recipes by the servings they give" {
    flour = Ingredient(name="Flour", unit="g", price=0.002, allergens=["gluten"]);
    butter = Ingredient(name="Butter", unit="g", price=0.01, allergens=["dairy"]);
    milk = Ingredient(name="Milk", unit="ml", price=0.001, allergens=["dairy"]);
    roux = Recipe(name="Roux", servings=2);
    roux +>:UsesIngredient(qty=50.0):+> flour;
    roux +>:UsesIngredient(qty=50.0):+> butter;
    sauce = Recipe(name="Bechamel", servings=4);
    sauce +>:UsesRecipe(servings=2.0):+> roux;
    sauce +>:UsesIngredient(qty=500.0):+> milk;
    assert abs(batch_cost(roux) - 0.6) < 1e-9;
    assert abs(batch_cost(sauce) - 1.1) < 1e-9;
    assert abs(serving_cost(sauce) - 0.275) < 1e-9;
    needs = {n.item.name: n.qty for n in expand(sauce, 2.0)};
    assert needs == {"Milk": 1000.0, "Flour": 100.0, "Butter": 100.0};
}

test "allergens are found however deep, with the used recipe that brings each" {
    egg = Ingredient(name="Egg", unit="piece", price=0.3, allergens=["egg"]);
    flour = Ingredient(name="Flour", unit="g", price=0.002, allergens=["gluten"]);
    pasta = Recipe(name="Pasta", servings=4);
    pasta +>:UsesIngredient(qty=2.0):+> egg;
    pasta +>:UsesIngredient(qty=200.0):+> flour;
    sheets = Recipe(name="Sheets", servings=4);
    sheets +>:UsesRecipe(servings=4.0):+> pasta;
    lasagne = Recipe(name="Lasagne", servings=6);
    lasagne +>:UsesRecipe(servings=4.0):+> sheets;
    lasagne +>:UsesIngredient(qty=1.0):+> egg;
    assert deep_allergens(lasagne) == ["gluten", "egg"];
    found = {a.allergen: a.paths for a in allergen_paths(lasagne)};
    assert [p.via for p in found["gluten"]] == ["Sheets"];
    assert found["gluten"][0].chain == ["Sheets", "Pasta"];
    assert sorted([p.via for p in found["egg"]]) == ["", "Sheets"];
}

test "a use that would make a recipe contain itself names the loop" {
    a = Recipe(name="A");
    b = Recipe(name="B");
    c = Recipe(name="C");
    a +>:UsesRecipe(servings=1.0):+> b;
    b +>:UsesRecipe(servings=1.0):+> c;
    assert loop_through(c, a) == ["C", "A", "B", "C"];
    assert loop_through(a, a) == ["A", "A"];
    assert loop_through(a, c) == [];
}

test "used in lists every user, directly or through others" {
    a = Recipe(name="A");
    b = Recipe(name="B");
    c = Recipe(name="C");
    d = Recipe(name="D");
    a +>:UsesRecipe(servings=1.0):+> b;
    b +>:UsesRecipe(servings=1.0):+> c;
    d +>:UsesRecipe(servings=1.0):+> c;
    users = {u.name: u for u in users_of(c)};
    assert sorted(users.keys()) == ["A", "B", "D"];
    assert users["B"].direct and users["D"].direct;
    assert not users["A"].direct and users["A"].through == ["B"];
}
