test "a recipe's cost and allergens reach through the recipes it uses" {
    flour = save_ingredient("", "Test flour", "g", 0.002, ["gluten"]).id;
    tomato = save_ingredient("", "Test tomato", "g", 0.004, []).id;
    cheese = save_ingredient("", "Test cheese", "g", 0.02, ["dairy"]).id;
    dough = save_recipe("", "Test dough", 2, ["Mix."]).id;
    sauce = save_recipe("", "Test sauce", 4, []).id;
    pizza = save_recipe("", "Test pizza", 2, []).id;
    assert add_use(dough, flour, 500.0).ok;
    assert add_use(sauce, tomato, 400.0).ok;
    assert add_use(pizza, dough, 2.0).ok;
    assert add_use(pizza, sauce, 1.0).ok;
    assert add_use(pizza, cheese, 100.0).ok;
    got = get_recipe(pizza);
    assert got is not None;
    assert abs(got.cost_total - (1.0 + 0.4 + 2.0)) < 0.0001;
    assert abs(got.cost_per_serving - 1.7) < 0.0001;
    names = [a.allergen for a in got.allergens];
    assert names == ["gluten", "dairy"];
    gluten = got.allergens[0];
    assert gluten.via == ["Test dough"];
    assert not gluten.direct;
    assert gluten.paths == ["Test dough › Test flour"];
    assert got.allergens[1].direct;
}

test "a use that would make a loop at any depth is refused and names the loop" {
    a = save_recipe("", "Loop A", 1, []).id;
    b = save_recipe("", "Loop B", 1, []).id;
    c = save_recipe("", "Loop C", 1, []).id;
    assert add_use(a, b, 1.0).ok;
    assert add_use(b, c, 1.0).ok;
    refused = add_use(c, a, 1.0);
    assert not refused.ok;
    assert "Loop C → Loop A → Loop B → Loop C" in refused.error;
    itself = add_use(a, a, 1.0);
    assert not itself.ok;
    assert "Loop A → Loop A" in itself.error;
}

test "used in lists every recipe above, directly or not" {
    base = save_recipe("", "Up base", 1, []).id;
    mid = save_recipe("", "Up mid", 1, []).id;
    top = save_recipe("", "Up top", 1, []).id;
    add_use(mid, base, 1.0);
    add_use(top, mid, 1.0);
    got = get_recipe(base);
    assert got is not None;
    assert [(u.name, u.direct) for u in got.used_in] == [("Up mid", True), ("Up top", False)];
}

test "a recipe another uses can't be deleted" {
    inner = save_recipe("", "Del inner", 1, []).id;
    outer = save_recipe("", "Del outer", 1, []).id;
    add_use(outer, inner, 1.0);
    refused = delete_recipe(inner);
    assert not refused.ok;
    assert "Del outer" in refused.error;
    assert delete_recipe(outer).ok;
    assert delete_recipe(inner).ok;
}
