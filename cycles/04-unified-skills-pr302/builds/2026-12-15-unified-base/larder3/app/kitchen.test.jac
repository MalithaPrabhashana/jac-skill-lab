test "a recipe inside a recipe costs and holds what is deep inside it" {
    flour = add_ingredient("Test flour", "g", 0.002, ["gluten"]);
    butter = add_ingredient("Test butter", "g", 0.01, ["dairy"]);
    egg = add_ingredient("Test egg", "piece", 0.5, ["egg"]);
    pastry = create_recipe("Test pastry", 4, ["Rub in", "Rest"]);
    set_use(pastry.id, "ingredient", flour.id, 200.0);
    set_use(pastry.id, "ingredient", butter.id, 100.0);
    tart = create_recipe("Test tart", 2, ["Bake"]);
    set_use(tart.id, "recipe", pastry.id, 2.0);
    d = set_use(tart.id, "ingredient", egg.id, 3.0);
    assert abs(d.total_cost - 2.2) < 0.0001;
    assert abs(d.cost_per_serving - 1.1) < 0.0001;
    assert d.allergens == ["gluten", "dairy", "egg"];
    gluten = [s for s in d.sources if s.allergen == "gluten"];
    assert len(gluten) == 1 and gluten[0].via_name == "Test pastry";
    assert gluten[0].path == ["Test pastry", "Test flour"];
    p = get_recipe(pastry.id);
    assert [u.name for u in p.used_in] == ["Test tart"];
}

test "a use that closes a loop is refused, naming the loop" {
    a = create_recipe("Loop A", 1, []);
    b = create_recipe("Loop B", 1, []);
    c = create_recipe("Loop C", 1, []);
    set_use(a.id, "recipe", b.id, 1.0);
    set_use(b.id, "recipe", c.id, 1.0);
    said = "";
    try {
        set_use(c.id, "recipe", a.id, 1.0);
    } except RemoteRejected as e {
        said = e.detail;
    }
    assert "Loop C → Loop A → Loop B → Loop C" in said;
    said = "";
    try {
        set_use(a.id, "recipe", a.id, 1.0);
    } except RemoteRejected as e {
        said = e.detail;
    }
    assert "itself" in said;
    used = get_recipe(c.id).used_in;
    assert [(u.name, u.direct) for u in used] == [("Loop A", False), ("Loop B", True)];
}

test "expanding a recipe scales every ingredient however deep" {
    sugar = add_ingredient("Exp sugar", "g", 0.001, []);
    syrup = create_recipe("Exp syrup", 2, []);
    set_use(syrup.id, "ingredient", sugar.id, 100.0);
    cake = create_recipe("Exp cake", 4, []);
    set_use(cake.id, "recipe", syrup.id, 1.0);
    set_use(cake.id, "ingredient", sugar.id, 40.0);
    into: dict[str, float] = {};
    expand(find_recipe(cake.id), 8.0, into);
    assert abs(into[sugar.id] - 180.0) < 0.0001;
}
