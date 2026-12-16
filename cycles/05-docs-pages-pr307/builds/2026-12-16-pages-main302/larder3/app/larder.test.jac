test "cost and allergens roll up through recipes used in recipes" {
    flour = save_ingredient("", "Test flour", "g", 0.002, ["gluten"]);
    milk = save_ingredient("", "Test milk", "ml", 0.001, ["dairy"]);
    nuts = save_ingredient("", "Test pine nuts", "g", 0.05, ["nuts", "bogus"]);
    assert nuts.allergens == ["nuts"];
    pesto = save_recipe("", "Test pesto", 4, ["Blend."]);
    use_ingredient(pesto.id, nuts.id, 40.0);
    dough = save_recipe("", "Test dough", 2, ["Mix.", "  ", "Knead."]);
    assert dough.steps == ["Mix.", "Knead."];
    use_ingredient(dough.id, flour.id, 500.0);
    use_ingredient(dough.id, milk.id, 200.0);
    pizza = save_recipe("", "Test pizza", 4, []);
    use_recipe(pizza.id, dough.id, 2.0);
    view = use_recipe(pizza.id, pesto.id, 2.0);
    assert abs(view.cost_total - 2.2) < 1e-9;
    assert abs(view.cost_per_serving - 0.55) < 1e-9;
    assert [t.allergen for t in view.allergens] == ["gluten", "dairy", "nuts"];
    gluten = view.allergens[0];
    assert gluten.recipes == ["Test dough"];
    assert gluten.paths == ["Test dough › Test flour"];
    assert not gluten.direct;
    assert [v.name for v in get_recipe(pesto.id).used_in] == ["Test pizza"];
}

test "a use that would make a loop is refused and names the loop" {
    a = save_recipe("", "Loop A", 1, []);
    b = save_recipe("", "Loop B", 1, []);
    c = save_recipe("", "Loop C", 1, []);
    use_recipe(a.id, b.id, 1.0);
    use_recipe(b.id, c.id, 1.0);
    said = "";
    try {
        use_recipe(c.id, a.id, 1.0);
    } except RemoteRejected as e {
        said = e.detail;
    }
    assert "Loop C → Loop A → Loop B → Loop C" in said;
    try {
        use_recipe(a.id, a.id, 1.0);
        said = "";
    } except RemoteRejected as e {
        said = e.detail;
    }
    assert "can't use itself" in said;
    used = get_recipe(c.id).used_in;
    assert [(u.name, u.through) for u in used] == [("Loop B", ""), ("Loop A", "Loop B")];
}

test "an ingredient or recipe still in use is not removed" {
    salt = save_ingredient("", "Test salt", "g", 0.001, []);
    brine = save_recipe("", "Test brine", 1, []);
    use_ingredient(brine.id, salt.id, 10.0);
    refused = False;
    try {
        delete_ingredient(salt.id);
    } except RemoteRejected {
        refused = True;
    }
    assert refused;
    drop_use(brine.id, salt.id);
    assert delete_ingredient(salt.id);
}
