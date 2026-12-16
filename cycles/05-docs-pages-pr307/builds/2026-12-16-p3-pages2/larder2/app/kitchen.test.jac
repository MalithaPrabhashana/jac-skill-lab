test "a recipe's cost adds its ingredients and the servings of recipes it uses" {
    flour = Ingredient(name="Flour", unit="g", price=0.002, allergens=["gluten"]);
    cheese = Ingredient(name="Cheese", unit="g", price=0.02, allergens=["dairy"]);
    dough = Recipe(name="Dough", servings=2);
    pizza = Recipe(name="Pizza", servings=4);
    dough +>:UsesIngredient(qty=500.0):+> flour;
    pizza +>:UsesRecipe(servings=1.0):+> dough;
    pizza +>:UsesIngredient(qty=100.0):+> cheese;
    assert abs(batch_cost(dough) - 1.0) < 1e-09;
    assert abs(batch_cost(pizza) - 2.5) < 1e-09;
    assert abs(recipe_card(pizza).cost_per_serving - 0.625) < 1e-09;
}

test "allergens are found however deep, with the recipe that brings each in" {
    flour = Ingredient(name="Flour", allergens=["gluten"]);
    egg = Ingredient(name="Egg", unit="piece", allergens=["egg"]);
    butter = Ingredient(name="Butter", allergens=["dairy"]);
    pastry = Recipe(name="Pastry");
    base = Recipe(name="Base");
    tart = Recipe(name="Tart");
    pastry +>:UsesIngredient(qty=200.0):+> flour;
    pastry +>:UsesIngredient(qty=1.0):+> egg;
    base +>:UsesRecipe(servings=1.0):+> pastry;
    tart +>:UsesRecipe(servings=1.0):+> base;
    tart +>:UsesIngredient(qty=50.0):+> butter;
    assert allergens_of(tart) == ["gluten", "dairy", "egg"];
    trails = allergen_trails(tart);
    gluten = [t for t in trails if t.allergen == "gluten"][0];
    assert gluten.brought_by == ["Base"];
    assert gluten.sources[0].via == ["Base", "Pastry"];
    assert gluten.sources[0].ingredient == "Flour";
    dairy = [t for t in trails if t.allergen == "dairy"][0];
    assert dairy.brought_by == [""];
}

test "a use that would make a recipe contain itself names the loop" {
    a = Recipe(name="A");
    b = Recipe(name="B");
    c = Recipe(name="C");
    a +>:UsesRecipe:+> b;
    b +>:UsesRecipe:+> c;
    assert loop_if_used(c, a) == ["C", "A", "B", "C"];
    assert loop_if_used(a, a) == ["A", "A"];
    assert loop_if_used(a, c) == [];
}

test "used in lists every recipe above, direct ones first" {
    sauce = Recipe(name="Sauce");
    lasagne = Recipe(name="Lasagne");
    feast = Recipe(name="Feast");
    pasta = Recipe(name="Pasta");
    lasagne +>:UsesRecipe:+> sauce;
    pasta +>:UsesRecipe:+> sauce;
    feast +>:UsesRecipe:+> lasagne;
    found = users_of(sauce);
    assert [(u.name, u.direct) for u in found] == [
        ("Lasagne", True),
        ("Pasta", True),
        ("Feast", False),
    ];
    assert users_of(feast) == [];
}

test "the shopping list expands used recipes and adds up each ingredient" {
    flour = Ingredient(name="Flour", unit="g", price=0.002);
    tomato = Ingredient(name="Tomato", unit="g", price=0.004);
    dough = Recipe(name="Dough", servings=2);
    sauce = Recipe(name="Sauce", servings=4);
    pizza = Recipe(name="Pizza", servings=2);
    bread = Recipe(name="Bread", servings=1);
    dough +>:UsesIngredient(qty=400.0):+> flour;
    sauce +>:UsesIngredient(qty=800.0):+> tomato;
    pizza +>:UsesRecipe(servings=2.0):+> dough;
    pizza +>:UsesRecipe(servings=1.0):+> sauce;
    bread +>:UsesIngredient(qty=300.0):+> flour;
    week = Week();
    week +>:Planned(day="Monday", servings=4.0):+> pizza;
    week +>:Planned(day="Friday", servings=1.0):+> bread;
    week +>:Planned(day="Tuesday", servings=2.0):+> sauce;
    shop = shopping_for(week);
    assert shop.meals == 3;
    by_name = {l.name: l.qty for l in shop.lines};
    assert abs(by_name["Flour"] - 1100.0) < 1e-09;
    assert abs(by_name["Tomato"] - 800.0) < 1e-09;
    assert abs(shop.total - (1100.0 * 0.002 + 800.0 * 0.004)) < 1e-09;
    assert [e.day for e in plan_entries(week)] == ["Monday", "Tuesday", "Friday"];
}
