test "a recipe inside a recipe adds its cost per serving used" {
    flour = root ++> Ingredient(name="Flour", unit="g", price=0.002, allergens=["gluten"]);
    milk = root ++> Ingredient(name="Milk", unit="ml", price=0.001, allergens=["dairy"]);
    butter = root ++> Ingredient(name="Butter", unit="g", price=0.01, allergens=["dairy"]);
    sauce = root ++> Recipe(name="Bechamel", servings=4);
    sauce +>:UsesIngredient(qty=500.0):+> milk;
    sauce +>:UsesIngredient(qty=40.0):+> flour;
    sauce +>:UsesIngredient(qty=40.0):+> butter;
    lasagne = root ++> Recipe(name="Lasagne", servings=2);
    lasagne +>:UsesRecipe(qty=2.0):+> sauce;
    lasagne +>:UsesIngredient(qty=100.0):+> flour;
    sauce_total = 500.0 * 0.001 + 40.0 * 0.002 + 40.0 * 0.01;
    assert abs(total_cost(sauce) - sauce_total) < 1e-9;
    expected = sauce_total / 4.0 * 2.0 + 100.0 * 0.002;
    assert abs(total_cost(lasagne) - expected) < 1e-9;
    assert abs(serving_cost(lasagne) - expected / 2.0) < 1e-9;
}

test "allergens are found however deep, with the used recipe that brings each" {
    egg = Ingredient(name="Egg", unit="piece", price=0.3, allergens=["egg"]);
    nut = Ingredient(name="Almond", unit="g", price=0.02, allergens=["nuts"]);
    salt = Ingredient(name="Salt", unit="g", price=0.0, allergens=[]);
    inner = Recipe(name="Praline", servings=1);
    inner +>:UsesIngredient(qty=10.0):+> nut;
    middle = Recipe(name="Cream", servings=2);
    middle +>:UsesRecipe(qty=1.0):+> inner;
    middle +>:UsesIngredient(qty=2.0):+> egg;
    top = Recipe(name="Cake", servings=8);
    top +>:UsesRecipe(qty=2.0):+> middle;
    top +>:UsesIngredient(qty=1.0):+> salt;
    found = allergen_report(top);
    assert [a.allergen for a in found] == ["egg", "nuts"];
    nuts = [a for a in found if a.allergen == "nuts"][0];
    assert nuts.sources[0].via == "Cream";
    assert nuts.sources[0].chain == ["Cream", "Praline", "Almond"];
    direct = allergen_report(middle);
    eggs = [a for a in direct if a.allergen == "egg"][0];
    assert eggs.sources[0].via == "";
    assert eggs.sources[0].chain == ["Egg"];
}

test "a use that would make a recipe contain itself is found, with the loop" {
    a = Recipe(name="A", servings=1);
    b = Recipe(name="B", servings=1);
    c = Recipe(name="C", servings=1);
    a +>:UsesRecipe(qty=1.0):+> b;
    b +>:UsesRecipe(qty=1.0):+> c;
    assert loop_through(c, a) == ["C", "A", "B", "C"];
    assert loop_through(a, a) == ["A", "A"];
    assert loop_through(a, c) == [];
}

test "used in lists every recipe above, and marks the direct ones" {
    base = root ++> Recipe(name="Dough", servings=1);
    pizza = root ++> Recipe(name="Pizza", servings=1);
    party = root ++> Recipe(name="Party", servings=1);
    pizza +>:UsesRecipe(qty=1.0):+> base;
    party +>:UsesRecipe(qty=3.0):+> pizza;
    party +>:UsesRecipe(qty=1.0):+> base;
    refs = users_of(base);
    assert [(r.name, r.direct) for r in refs] == [("Party", True), ("Pizza", True)];
    up = users_of(pizza);
    assert [(r.name, r.direct) for r in up] == [("Party", True)];
    assert len(users_of(party)) == 0;
}

test "the shopping list expands used recipes and adds quantities per ingredient" {
    flour = Ingredient(name="Flour", unit="g", price=0.002, allergens=["gluten"]);
    water = Ingredient(name="Water", unit="ml", price=0.0, allergens=[]);
    cheese = Ingredient(name="Cheese", unit="g", price=0.02, allergens=["dairy"]);
    dough = Recipe(name="Dough", servings=2);
    dough +>:UsesIngredient(qty=300.0):+> flour;
    dough +>:UsesIngredient(qty=200.0):+> water;
    pizza = Recipe(name="Pizza", servings=4);
    pizza +>:UsesRecipe(qty=2.0):+> dough;
    pizza +>:UsesIngredient(qty=200.0):+> cheese;
    bread = Recipe(name="Flatbread", servings=1);
    bread +>:UsesIngredient(qty=50.0):+> flour;
    monday = PlanEntry(day="Monday", servings=2.0);
    monday +>:Cooks:+> pizza;
    tuesday = PlanEntry(day="Tuesday", servings=3.0);
    tuesday +>:Cooks:+> bread;
    shop = shop_for([monday, tuesday]);
    got = {s.name: s.qty for s in shop.items};
    assert got == {"Cheese": 100.0, "Flour": 300.0, "Water": 100.0};
    assert shop.meals == 2;
    assert abs(shop.total - (300.0 * 0.002 + 100.0 * 0.02)) < 1e-9;
    flour_row = [s for s in shop.items if s.name == "Flour"][0];
    assert flour_row.recipes == ["Flatbread", "Pizza"];
}
