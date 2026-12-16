test "cost and allergens reach through recipes inside recipes" {
    flour = root ++> Ingredient(name="Flour", unit="g", price=0.002, allergens=["gluten"]);
    butter = root ++> Ingredient(name="Butter", unit="g", price=0.01, allergens=["dairy"]);
    milk = root ++> Ingredient(name="Milk", unit="ml", price=0.001, allergens=["dairy"]);
    egg = root ++> Ingredient(name="Egg", unit="piece", price=0.3, allergens=["egg"]);
    roux = root ++> Recipe(name="Roux", servings=2);
    roux +>:UsesIngredient(quantity=50.0):+> flour;
    roux +>:UsesIngredient(quantity=50.0):+> butter;
    bechamel = root ++> Recipe(name="Bechamel", servings=4);
    bechamel +>:UsesRecipe(quantity=2.0):+> roux;
    bechamel +>:UsesIngredient(quantity=500.0):+> milk;
    lasagne = root ++> Recipe(name="Lasagne", servings=6);
    lasagne +>:UsesRecipe(quantity=4.0):+> bechamel;
    lasagne +>:UsesIngredient(quantity=2.0):+> egg;
    costs: dict[str, float] = {};
    assert abs(total_cost(roux, costs) - 0.6) < 1e-9;
    assert abs(cost_per_serving(bechamel, costs) - 0.275) < 1e-9;
    assert abs(total_cost(lasagne, costs) - 1.7) < 1e-9;
    memo: dict[str, list[AllergenSource]] = {};
    sources = allergen_sources(lasagne, memo);
    assert allergens_of(sources) == ["gluten", "dairy", "egg"];
    gluten = [s for s in sources if s.allergen == "gluten"];
    assert len(gluten) == 1;
    assert gluten[0].via == "Bechamel";
    assert gluten[0].path == ["Lasagne", "Bechamel", "Roux", "Flour"];
    eggs = [s for s in sources if s.allergen == "egg"];
    assert eggs[0].via == "";
    need: dict[str, float] = {};
    expand(lasagne, 1.0, need);
    assert abs(need[jid(flour)] - 50.0) < 1e-9;
    assert abs(need[jid(milk)] - 500.0) < 1e-9;
    assert abs(need[jid(egg)] - 2.0) < 1e-9;
    users = used_in(roux);
    assert [u.name for u in users] == ["Bechamel", "Lasagne"];
    assert users[1].depth == 2;
    assert users[1].path == ["Lasagne", "Bechamel", "Roux"];
}

test "a use that would make a recipe contain itself is a loop" {
    a = root ++> Recipe(name="A", servings=1);
    b = root ++> Recipe(name="B", servings=1);
    c = root ++> Recipe(name="C", servings=1);
    a +>:UsesRecipe(quantity=1.0):+> b;
    b +>:UsesRecipe(quantity=1.0):+> c;
    assert loop_path(c, a) == ["C", "A", "B", "C"];
    assert loop_path(a, a) == ["A", "A"];
    assert loop_path(a, c) == [];
}

test "allergens keep the fixed list and its order" {
    assert clean_allergens(["Soy", "gluten", "wheat"]) == ["gluten", "soy"];
    assert ingredient_problem("Salt", "kg", 1.0) != "";
    assert ingredient_problem("Salt", "g", 0.001) == "";
}
