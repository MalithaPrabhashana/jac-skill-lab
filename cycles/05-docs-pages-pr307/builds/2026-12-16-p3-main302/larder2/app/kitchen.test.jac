test "cost rolls up through used recipes, per serving" {
    flour = Ingredient(name="Flour", unit="g", price=0.002, allergens=["gluten"]);
    tomato = Ingredient(name="Tomato", unit="g", price=0.004);
    cheese = Ingredient(name="Cheese", unit="g", price=0.01, allergens=["dairy"]);
    dough = Recipe(name="Dough", servings=4);
    dough +>:UsesIngredient(qty=500.0):+> flour;
    sauce = Recipe(name="Sauce", servings=2);
    sauce +>:UsesIngredient(qty=400.0):+> tomato;
    pizza = Recipe(name="Pizza", servings=2);
    pizza +>:UsesRecipe(servings=2.0):+> dough;
    pizza +>:UsesRecipe(servings=1.0):+> sauce;
    pizza +>:UsesIngredient(qty=100.0):+> cheese;
    assert abs(batch_cost(dough) - 1.0) < 0.000001;
    assert abs(serving_cost(sauce) - 0.8) < 0.000001;
    assert abs(batch_cost(pizza) - (0.5 + 0.8 + 1.0)) < 0.000001;
    assert abs(serving_cost(pizza) - 1.15) < 0.000001;
}

test "allergens are found at any depth, with the recipe that brings each" {
    egg = Ingredient(name="Egg", unit="piece", price=0.3, allergens=["egg"]);
    flour = Ingredient(name="Flour", unit="g", price=0.002, allergens=["gluten"]);
    pasta = Recipe(name="Pasta", servings=2);
    pasta +>:UsesIngredient(qty=2.0):+> egg;
    pasta +>:UsesIngredient(qty=200.0):+> flour;
    lasagne = Recipe(name="Lasagne", servings=4);
    lasagne +>:UsesRecipe(servings=2.0):+> pasta;
    dinner = Recipe(name="Dinner", servings=4);
    dinner +>:UsesRecipe(servings=4.0):+> lasagne;
    dinner +>:UsesIngredient(qty=1.0):+> egg;
    assert allergens_of(dinner) == ["gluten", "egg"];
    sources = allergen_sources(dinner);
    by_name = {s.allergen: s for s in sources};
    assert by_name["gluten"].recipes == ["Lasagne"];
    assert by_name["gluten"].paths == [["Lasagne", "Pasta", "Flour"]];
    assert not by_name["gluten"].direct;
    assert by_name["egg"].direct;
    assert ["Egg"] in by_name["egg"].paths;
    assert ["Lasagne", "Pasta", "Egg"] in by_name["egg"].paths;
}

test "a use that would make a loop names the recipes in it" {
    a = Recipe(name="A", servings=1);
    b = Recipe(name="B", servings=1);
    c = Recipe(name="C", servings=1);
    a +>:UsesRecipe(servings=1.0):+> b;
    b +>:UsesRecipe(servings=1.0):+> c;
    assert loop_if_used(c, a) == ["C", "A", "B", "C"];
    assert loop_if_used(a, a) == ["A", "A"];
    assert loop_if_used(a, c) == [];
    assert loop_if_used(c, b) == ["C", "B", "C"];
}

test "used in finds every recipe above, direct or not" {
    base = Recipe(name="Stock", servings=4);
    soup = Recipe(name="Soup", servings=2);
    stew = Recipe(name="Stew", servings=2);
    feast = Recipe(name="Feast", servings=8);
    soup +>:UsesRecipe(servings=1.0):+> base;
    stew +>:UsesRecipe(servings=2.0):+> base;
    feast +>:UsesRecipe(servings=2.0):+> soup;
    feast +>:UsesRecipe(servings=2.0):+> stew;
    refs = used_in(base);
    assert [r.name for r in refs] == ["Soup", "Stew", "Feast"];
    assert [r.direct for r in refs] == [True, True, False];
}

test "expand adds quantities per ingredient through every level" {
    flour = Ingredient(name="Flour", unit="g", price=0.002);
    dough = Recipe(name="Dough", servings=4);
    dough +>:UsesIngredient(qty=400.0):+> flour;
    pie = Recipe(name="Pie", servings=2);
    pie +>:UsesRecipe(servings=2.0):+> dough;
    pie +>:UsesIngredient(qty=50.0):+> flour;
    into: dict[str, float] = {};
    expand(pie, 2.0, into);
    assert abs(into[jid(flour)] - (2.0 * (50.0 + 200.0))) < 0.000001;
}
