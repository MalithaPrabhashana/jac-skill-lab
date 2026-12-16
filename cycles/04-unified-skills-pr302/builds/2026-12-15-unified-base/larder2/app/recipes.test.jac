test "cost and allergens add up through nested recipes" {
    flour = root ++> Ingredient(name="Flour", unit="g", price=0.002, allergens=["gluten"]);
    butter = root ++> Ingredient(name="Butter", unit="g", price=0.01, allergens=["dairy"]);
    milk = root ++> Ingredient(name="Milk", unit="ml", price=0.001, allergens=["dairy"]);
    roux = root ++> Recipe(name="Roux", servings=2);
    sauce = root ++> Recipe(name="Sauce", servings=4);
    roux +>:UsesIngredient(quantity=50.0):+> butter;
    roux +>:UsesIngredient(quantity=50.0):+> flour;
    sauce +>:UsesRecipe(servings=2.0):+> roux;
    sauce +>:UsesIngredient(quantity=500.0):+> milk;
    assert abs(total_cost(roux, {}) - 0.6) < 1e-9;
    assert abs(total_cost(sauce, {}) - 1.1) < 1e-9;
    chains = allergen_chains(sauce, {});
    assert sorted(chains.keys()) == ["dairy", "gluten"];
    assert ["Roux", "Flour"] in chains["gluten"];
    assert ["Milk"] in chains["dairy"];
}

test "a loop is found however deep it goes" {
    a = root ++> Recipe(name="A", servings=1);
    b = root ++> Recipe(name="B", servings=1);
    c = root ++> Recipe(name="C", servings=1);
    a +>:UsesRecipe(servings=1.0):+> b;
    b +>:UsesRecipe(servings=1.0):+> c;
    assert [r.name for r in loop_through(a, c)] == ["A", "B", "C"];
    assert loop_through(c, a) == [];
    assert [r.name for r in loop_through(a, a)] == ["A"];
    assert [u.name for u in users_of(c)] == ["B", "A"];
    assert users_of(c)[1].chain == "A → B → C";
}

test "expanding a recipe scales and adds quantities per ingredient" {
    egg = root ++> Ingredient(name="Egg", unit="piece", price=0.3);
    dough = root ++> Recipe(name="Dough", servings=2);
    pie = root ++> Recipe(name="Pie", servings=4);
    dough +>:UsesIngredient(quantity=2.0):+> egg;
    pie +>:UsesRecipe(servings=2.0):+> dough;
    pie +>:UsesIngredient(quantity=1.0):+> egg;
    totals: dict[str, float] = {};
    found: dict[str, Ingredient] = {};
    expand(pie, 8.0, totals, found, 0);
    assert totals[jid(egg)] == 6.0;
}
