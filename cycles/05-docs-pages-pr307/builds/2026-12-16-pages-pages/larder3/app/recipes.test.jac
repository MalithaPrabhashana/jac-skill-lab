test "cost, allergens and needs reach through recipes inside recipes" {
    milk = Ingredient(name="Milk", unit="ml", price=0.002, allergens=["dairy"]);
    flour = Ingredient(name="Flour", unit="g", price=0.001, allergens=["gluten"]);
    pasta = Ingredient(name="Pasta", unit="g", price=0.004, allergens=["gluten", "egg"]);
    root ++> milk;
    root ++> flour;
    root ++> pasta;
    sauce = Recipe(name="Bechamel", servings=4);
    dish = Recipe(name="Lasagne", servings=2);
    root ++> sauce;
    root ++> dish;
    sauce +>:UsesIngredient(qty=500.0):+> milk;
    sauce +>:UsesIngredient(qty=40.0):+> flour;
    dish +>:UsesIngredient(qty=250.0):+> pasta;
    dish +>:UsesRecipe(servings=2.0):+> sauce;
    assert abs(total_cost(sauce, []) - 1.04) < 1e-9;
    assert abs(total_cost(dish, []) - 1.52) < 1e-9;
    assert abs(per_serving(dish) - 0.76) < 1e-9;
    assert allergens_of(dish) == ["gluten", "dairy", "egg"];
    sources = allergen_sources(dish);
    dairy = [s for s in sources if s.allergen == "dairy"][0];
    assert dairy.recipes == ["Bechamel"] and dairy.direct == [];
    assert dairy.paths == ["Bechamel › Milk"];
    gluten = [s for s in sources if s.allergen == "gluten"][0];
    assert gluten.direct == ["Pasta"] and gluten.recipes == ["Bechamel"];
    needs = needs_of(dish, 4.0, []);
    assert abs(needs[jid(milk)] - 500.0) < 1e-9;
    assert abs(needs[jid(pasta)] - 500.0) < 1e-9;
    users = users_of(sauce);
    assert len(users) == 1 and users[0].name == "Lasagne" and users[0].direct;
}

test "a use that would make a recipe contain itself names the loop" {
    a = Recipe(name="A", servings=1);
    b = Recipe(name="B", servings=1);
    c = Recipe(name="C", servings=1);
    root ++> a;
    root ++> b;
    root ++> c;
    a +>:UsesRecipe(servings=1.0):+> b;
    b +>:UsesRecipe(servings=1.0):+> c;
    assert loop_if_used(c, a) == ["C", "A", "B", "C"];
    assert loop_if_used(a, a) == ["A", "A"];
    assert loop_if_used(a, c) == [];
    users = users_of(c);
    assert [u.name for u in users] == ["B", "A"];
    assert users[1].direct == False and users[1].path == "A › B › C";
}
