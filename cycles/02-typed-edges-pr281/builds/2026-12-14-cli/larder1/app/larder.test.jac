test "cost per serving follows recipes inside recipes" {
    flour = add_ingredient("Test flour", "g", 0.002, ["gluten"]).id;
    butter = add_ingredient("Test butter", "g", 0.01, ["dairy"]).id;
    sauce = create_recipe("Test sauce", 4, ["Melt"]).id;
    dish = create_recipe("Test dish", 2, ["Bake"]).id;
    assert add_use(sauce, "ingredient", butter, 40.0).ok;
    assert add_use(sauce, "ingredient", flour, 100.0).ok;
    assert add_use(dish, "recipe", sauce, 2.0).ok;
    d = recipe_detail(dish);
    assert d is not None;
    assert abs(d.total_cost - 0.3) < 0.000001;
    assert abs(d.cost_per_serving - 0.15) < 0.000001;
    assert [a.allergen for a in d.allergens] == ["gluten", "dairy"];
    assert d.allergens[1].via == ["Test sauce"];
}

test "a use that would make a loop is refused and names the loop" {
    a = create_recipe("Loop A", 1, []).id;
    b = create_recipe("Loop B", 1, []).id;
    c = create_recipe("Loop C", 1, []).id;
    assert add_use(a, "recipe", b, 1.0).ok;
    assert add_use(b, "recipe", c, 1.0).ok;
    refused = add_use(c, "recipe", a, 1.0);
    assert not refused.ok;
    assert "Loop C → Loop A → Loop B → Loop C" in refused.error;
    assert not add_use(a, "recipe", a, 1.0).ok;
    found = recipe_detail(c);
    assert found is not None;
    assert sorted([u.name for u in found.used_in]) == ["Loop A", "Loop B"];
}

test "the shopping list expands used recipes and adds quantities up" {
    egg = add_ingredient("Shop egg", "piece", 0.5, ["egg"]).id;
    base = create_recipe("Shop base", 2, []).id;
    top = create_recipe("Shop top", 4, []).id;
    assert add_use(base, "ingredient", egg, 2.0).ok;
    assert add_use(top, "ingredient", egg, 1.0).ok;
    assert add_use(top, "recipe", base, 2.0).ok;
    assert add_meal(0, top, 8).ok;
    lines = [l for l in shopping_list().lines if l.name == "Shop egg"];
    assert len(lines) == 1;
    assert lines[0].quantity == 6.0;
    assert lines[0].cost == 3.0;
}
