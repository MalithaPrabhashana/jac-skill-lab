test "an ingredient needs a name, a known unit, a price and known allergens" {
    assert ingredient_problem("Flour", "g", 0.002, ["gluten"]) == "";
    assert ingredient_problem("  ", "g", 1.0, []) != "";
    assert ingredient_problem("Flour", "cup", 1.0, []) != "";
    assert ingredient_problem("Flour", "g", -1.0, []) != "";
    assert ingredient_problem("Flour", "g", 1.0, ["shellfish"]) != "";
}

test "ingredients are found by name whatever the case" {
    flour = root ++> Ingredient(name="Plain flour", unit="g", price=0.002, allergens=["gluten"]);
    assert ingredient_named("plain FLOUR") is flour;
    assert ingredient_named("plain flour", except_id=jid(flour)) is None;
    assert my_ingredient(jid(flour)) is flour;
    assert my_ingredient("nope") is None;
    v = view_ingredient(flour);
    assert v.name == "Plain flour" and v.allergens == ["gluten"];
}

test "cost, allergens and used-in reach through recipes inside recipes" {
    flour = root ++> Ingredient(name="Flour", unit="g", price=0.002, allergens=["gluten"]);
    milk = root ++> Ingredient(name="Milk", unit="ml", price=0.001, allergens=["dairy"]);
    egg = root ++> Ingredient(name="Egg", unit="piece", price=0.3, allergens=["egg"]);
    basil = root ++> Ingredient(name="Basil", unit="g", price=0.05);
    dough = root ++> Recipe(name="Dough", servings=4);
    dough +>:UsesIngredient(quantity=500.0):+> flour;
    dough +>:UsesIngredient(quantity=2.0):+> egg;
    sauce = root ++> Recipe(name="White sauce", servings=2);
    sauce +>:UsesIngredient(quantity=400.0):+> milk;
    sauce +>:UsesRecipe(servings=1.0):+> dough;
    lasagne = root ++> Recipe(name="Lasagne", servings=6);
    lasagne +>:UsesRecipe(servings=4.0):+> dough;
    lasagne +>:UsesRecipe(servings=2.0):+> sauce;
    lasagne +>:UsesIngredient(quantity=10.0):+> basil;

    assert abs(total_cost(dough) - 1.6) < 1e-9;
    assert abs(serving_cost(dough) - 0.4) < 1e-9;
    assert abs(total_cost(sauce) - 0.8) < 1e-9;
    assert abs(total_cost(lasagne) - (1.6 + 0.8 + 0.5)) < 1e-9;
    assert allergens_of(lasagne) == ["gluten", "dairy", "egg"];

    sources = allergen_sources(lasagne);
    gluten = [s for s in sources if s.allergen == "gluten"][0];
    assert gluten.via == ["Dough", "White sauce"];
    assert "White sauce → Dough → Flour" in gluten.paths;
    dairy = [s for s in sources if s.allergen == "dairy"][0];
    assert dairy.paths == ["White sauce → Milk"];
    assert [s.via for s in allergen_sources(sauce) if s.allergen == "dairy"][0] == [""];

    found = used_in(dough);
    assert {u.name for u in found} == {"White sauce", "Lasagne"};
    assert all(u.direct for u in found);
    users_of_sauce = used_in(sauce);
    assert [u.name for u in users_of_sauce] == ["Lasagne"];

    assert loop_through(dough, lasagne) == ["Dough", "Lasagne", "Dough"];
    assert loop_through(dough, sauce) == ["Dough", "White sauce", "Dough"];
    assert loop_through(dough, dough) == ["Dough", "Dough"];
    pesto = root ++> Recipe(name="Pesto", servings=1);
    assert loop_through(lasagne, pesto) == [];

    totals: dict[str, float] = {};
    add_ingredients(lasagne, 1.0, totals);
    assert abs(totals[jid(flour)] - 625.0) < 1e-9;
    assert abs(totals[jid(egg)] - 2.5) < 1e-9;
    assert abs(totals[jid(milk)] - 400.0) < 1e-9;
    assert abs(totals[jid(basil)] - 10.0) < 1e-9;
}

test "indirect users say which recipe they come through" {
    base = root ++> Recipe(name="Stock", servings=10);
    soup = root ++> Recipe(name="Soup", servings=4);
    meal = root ++> Recipe(name="Supper", servings=2);
    soup +>:UsesRecipe(servings=3.0):+> base;
    meal +>:UsesRecipe(servings=2.0):+> soup;
    found = used_in(base);
    assert [(u.name, u.direct, u.through) for u in found] == [
        ("Soup", True, ""),
        ("Supper", False, "Soup"),
    ];
}
