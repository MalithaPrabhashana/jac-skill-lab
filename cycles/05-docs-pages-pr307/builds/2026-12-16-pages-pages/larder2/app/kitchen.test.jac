test "cost and allergens follow recipes inside recipes" {
    flour = root ++> Ingredient(name="Flour", unit="g", price=0.002, allergens=["gluten"]);
    milk = root ++> Ingredient(name="Milk", unit="ml", price=0.001, allergens=["dairy"]);
    egg = root ++> Ingredient(name="Egg", unit="piece", price=0.3, allergens=["egg"]);
    sauce = root ++> Recipe(name="Bechamel", servings=4);
    sauce +>:Uses(qty=40.0):+> flour;
    sauce +>:Uses(qty=400.0):+> milk;
    lasagne = root ++> Recipe(name="Lasagne", servings=2);
    lasagne +>:Uses(qty=2.0):+> sauce;
    lasagne +>:Uses(qty=2.0):+> egg;
    assert abs(sauce.total_cost() - 0.48) < 1e-9;
    assert abs(lasagne.total_cost() - (0.24 + 0.6)) < 1e-9;
    assert abs(lasagne.per_serving() - 0.42) < 1e-9;
    assert lasagne.contains() == ["gluten", "dairy", "egg"];
    d = recipe_detail(lasagne);
    found = {a.allergen: a.trails for a in d.allergens};
    assert found["gluten"] == [["Bechamel", "Flour"]];
    assert found["egg"] == [["Egg"]];
    assert [u.name for u in recipe_detail(sauce).used_in] == ["Lasagne"];
}

test "a use that would close a loop is found at any depth" {
    a = root ++> Recipe(name="A");
    b = root ++> Recipe(name="B");
    c = root ++> Recipe(name="C");
    a +>:Uses:+> b;
    b +>:Uses:+> c;
    assert loop_through(c, a) == ["C", "A", "B", "C"];
    assert loop_through(a, a) == ["A", "A"];
    assert loop_through(a, c) == [];
    top = root ++> Recipe(name="Top");
    top +>:Uses:+> a;
    assert [u.name for u in used_in(c)] == ["B", "A", "Top"];
    assert [u.direct for u in used_in(c)] == [True, False, False];
}
