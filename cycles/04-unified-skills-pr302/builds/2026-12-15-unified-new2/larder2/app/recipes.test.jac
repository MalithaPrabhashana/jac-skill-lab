test "cost and allergens reach through nested recipes" {
    flour = root ++> Ingredient(name="T flour", unit="g", price=0.002, allergens=["gluten"]);
    milk = root ++> Ingredient(name="T milk", unit="ml", price=0.001, allergens=["dairy"]);
    dough = root ++> Recipe(name="T dough", servings=2, steps=[]);
    pie = root ++> Recipe(name="T pie", servings=4, steps=[]);
    assert set_use(jid(dough), "ingredient", jid(flour), 100.0).ok;
    assert set_use(jid(pie), "recipe", jid(dough), 1.0).ok;
    assert set_use(jid(pie), "ingredient", jid(milk), 200.0).ok;
    d = recipe_detail(jid(pie));
    assert d is not None;
    assert abs(d.total_cost - 0.3) < 0.000001;
    assert abs(d.cost_per_serving - 0.075) < 0.000001;
    assert [a.allergen for a in d.allergens] == ["gluten", "dairy"];
    assert d.allergens[0].sources[0].path == ["T dough"];
}

test "a use that would make a loop is refused and named" {
    a = root ++> Recipe(name="T a", servings=1, steps=[]);
    b = root ++> Recipe(name="T b", servings=1, steps=[]);
    c = root ++> Recipe(name="T c", servings=1, steps=[]);
    assert set_use(jid(a), "recipe", jid(b), 1.0).ok;
    assert set_use(jid(b), "recipe", jid(c), 1.0).ok;
    out = set_use(jid(c), "recipe", jid(a), 1.0);
    assert not out.ok;
    assert "T c → T a → T b → T c" in out.error;
    assert not set_use(jid(a), "recipe", jid(a), 1.0).ok;
    found = recipe_detail(jid(c));
    assert found is not None;
    assert [(l.name, l.depth) for l in found.used_in] == [("T b", 1), ("T a", 2)];
}
