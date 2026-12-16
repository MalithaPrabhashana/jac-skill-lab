glob flour: Ingredient = Ingredient(name="Flour", unit="g", price=0.002, allergens=["gluten"]),
     butter: Ingredient = Ingredient(name="Butter", unit="g", price=0.01, allergens=["dairy"]),
     milk: Ingredient = Ingredient(name="Milk", unit="ml", price=0.001, allergens=["dairy"]),
     egg: Ingredient = Ingredient(name="Egg", unit="piece", price=0.3, allergens=["egg"]),
     sauce: Recipe = Recipe(name="Béchamel", servings=4),
     dough: Recipe = Recipe(name="Pasta dough", servings=4),
     lasagne: Recipe = Recipe(name="Lasagne", servings=6),
     tray: Recipe = Recipe(name="Party tray", servings=2);

with entry {
    sauce +>:UsesIngredient(qty=50.0):+> butter;
    sauce +>:UsesIngredient(qty=50.0):+> flour;
    sauce +>:UsesIngredient(qty=500.0):+> milk;
    dough +>:UsesIngredient(qty=400.0):+> flour;
    dough +>:UsesIngredient(qty=4.0):+> egg;
    lasagne +>:UsesRecipe(servings=4.0):+> sauce;
    lasagne +>:UsesRecipe(servings=4.0):+> dough;
    tray +>:UsesRecipe(servings=3.0):+> lasagne;
}

test "a recipe's cost adds its ingredients and the servings of the recipes it uses" {
    assert abs(batch_cost(sauce, {}) - 1.1) < 1e-9;
    assert abs(serving_cost(dough, {}) - 0.5) < 1e-9;
    assert abs(batch_cost(lasagne, {}) - 3.1) < 1e-9;
    assert abs(serving_cost(lasagne, {}) - 3.1 / 6) < 1e-9;
    assert abs(batch_cost(tray, {}) - 3.1 / 2) < 1e-9;
}

test "allergens are found however deep they are" {
    assert allergens_in(lasagne, {}) == ["gluten", "dairy", "egg"];
    assert allergens_in(tray, {}) == ["gluten", "dairy", "egg"];
    assert allergens_in(dough, {}) == ["gluten", "egg"];
}

test "each allergen says which used recipe brings it in" {
    trails = {t.allergen: t for t in allergen_trails(lasagne)};
    assert trails["dairy"].via == ["Béchamel"];
    assert trails["dairy"].ingredients == [];
    assert trails["dairy"].paths == ["Béchamel → Butter", "Béchamel → Milk"];
    assert trails["gluten"].via == ["Béchamel", "Pasta dough"];
    assert trails["egg"].via == ["Pasta dough"];
    deep = {t.allergen: t for t in allergen_trails(tray)};
    assert deep["egg"].paths == ["Lasagne → Pasta dough → Egg"];
}

test "a use that would make a recipe contain itself names the loop" {
    assert loop_path(sauce, tray) == ["Béchamel", "Party tray", "Lasagne", "Béchamel"];
    assert loop_path(sauce, sauce) == ["Béchamel", "Béchamel"];
    assert loop_path(tray, sauce) == [];
    assert loop_path(dough, sauce) == [];
}

test "used in lists every recipe above, direct ones first" {
    links = users_of(sauce);
    assert [l.name for l in links] == ["Lasagne", "Party tray"];
    assert [l.direct for l in links] == [True, False];
    assert users_of(tray) == [];
}

test "a recipe's detail lists what it uses with its cost" {
    d = recipe_detail(lasagne);
    assert [u.name for u in d.uses] == ["Béchamel", "Pasta dough"];
    assert d.uses[0].kind == "recipe";
    assert abs(d.uses[0].cost - 1.1) < 1e-9;
    assert d.uses[1].allergens == ["gluten", "egg"];
    assert abs(d.cost_per_serving - 3.1 / 6) < 1e-9;
}

test "names and recipes are checked before they are kept" {
    assert same_name("  Plain   Flour ", "plain flour");
    assert ingredient_problem("Salt", "cup", 1.0, []) != "";
    assert ingredient_problem("Salt", "g", 0.001, ["peanut"]) != "";
    assert ingredient_problem("Salt", "g", 0.001, []) == "";
    assert recipe_problem("Soup", 0, []) != "";
    assert recipe_problem("", 2, []) != "";
    assert clean_steps([" Boil ", "", "  ", "Serve"]) == ["Boil", "Serve"];
}

test "the shopping list expands used recipes and adds up each ingredient" {
    week = Week();
    week +>:Planned(day=0, servings=6.0):+> lasagne;
    week +>:Planned(day=2, servings=2.0):+> sauce;
    plans = [edge week ->:Planned:->];
    s = shop(plans);
    got = {l.name: l for l in s.lines};
    assert sorted(got.keys()) == ["Butter", "Egg", "Flour", "Milk"];
    assert abs(got["Butter"].qty - 75.0) < 1e-9;
    assert abs(got["Milk"].qty - 750.0) < 1e-9;
    assert abs(got["Flour"].qty - 475.0) < 1e-9;
    assert abs(got["Egg"].qty - 4.0) < 1e-9;
    assert got["Flour"].dishes == ["Béchamel", "Lasagne"];
    assert abs(s.total - (3.1 + 0.55)) < 1e-9;
    assert s.dishes == 2;
    assert s.unpriced == 0;
}

test "half a batch needs half of everything, however deep" {
    week = Week();
    week +>:Planned(day=4, servings=1.0):+> tray;
    s = shop([edge week ->:Planned:->]);
    got = {l.name: l.qty for l in s.lines};
    assert abs(got["Egg"] - 4.0 * 0.5 * 3 / 6 * 2 / 2) < 1e-9;
    assert abs(s.total - 3.1 / 4) < 1e-9;
}
