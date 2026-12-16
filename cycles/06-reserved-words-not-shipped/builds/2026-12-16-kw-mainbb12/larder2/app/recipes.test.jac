test "cost per serving adds used recipes by the servings they use" {
    flour = make_ingredient("T Flour", "g", 0.002, ["gluten"]);
    butter = make_ingredient("T Butter", "g", 0.01, ["dairy", "bogus"]);
    dough = make_recipe("T Dough", 2, ["Mix", "  "]);
    connect_use(dough, "ingredient", jid(flour), 500.0);
    connect_use(dough, "ingredient", jid(butter), 50.0);
    tart = make_recipe("T Tart", 4, []);
    connect_use(tart, "recipe", jid(dough), 2.0);
    assert dough.steps == ["Mix"];
    assert butter.allergens == ["dairy"];
    assert abs(serving_cost(dough, {}) - 0.75) < 1e-9;
    assert abs(total_cost(tart, {}) - 1.5) < 1e-9;
    assert abs(serving_cost(tart, {}) - 0.375) < 1e-9;
}

test "allergens are found at any depth with the recipe that brings each in" {
    fish = make_ingredient("U Anchovy", "g", 0.05, ["fish"]);
    egg = make_ingredient("U Egg", "piece", 0.3, ["egg"]);
    sauce = make_recipe("U Sauce", 4, []);
    connect_use(sauce, "ingredient", jid(fish), 20.0);
    base = make_recipe("U Base", 2, []);
    connect_use(base, "recipe", jid(sauce), 1.0);
    dish = make_recipe("U Dish", 2, []);
    connect_use(dish, "recipe", jid(base), 1.0);
    connect_use(dish, "ingredient", jid(egg), 1.0);
    assert allergens_of(dish) == ["egg", "fish"];
    infos = allergen_infos(dish);
    fishy = [a for a in infos if a.allergen == "fish"][0];
    assert not fishy.direct;
    assert fishy.via == ["U Base"];
    assert fishy.sources[0].path == ["U Base", "U Sauce", "U Anchovy"];
    eggy = [a for a in infos if a.allergen == "egg"][0];
    assert eggy.direct;
    assert allergen_ingredients(dish, "fish") == ["U Anchovy"];
}

test "a use that would make a recipe contain itself is refused, naming the loop" {
    a = make_recipe("V A", 1, []);
    b = make_recipe("V B", 1, []);
    c = make_recipe("V C", 1, []);
    connect_use(a, "recipe", jid(b), 1.0);
    connect_use(b, "recipe", jid(c), 1.0);
    assert loop_between(c, a) == ["V C", "V A", "V B", "V C"];
    assert loop_between(a, a) == ["V A", "V A"];
    assert loop_between(a, c) == [];
    refused = "";
    try {
        connect_use(c, "recipe", jid(a), 1.0);
    } except RemoteRejected as e {
        refused = e.detail;
    }
    assert "V C → V A → V B → V C" in refused;
    assert len([c ->:UsesRecipe:->]) == 0;
}

test "used in lists every recipe above, directly or not" {
    low = make_recipe("W Low", 1, []);
    mid = make_recipe("W Mid", 1, []);
    top = make_recipe("W Top", 1, []);
    connect_use(mid, "recipe", jid(low), 1.0);
    connect_use(top, "recipe", jid(mid), 1.0);
    found = used_in_of(low);
    assert [u.name for u in found] == ["W Mid", "W Top"];
    assert [u.depth for u in found] == [1, 2];
    assert found[1].path == ["W Top", "W Mid", "W Low"];
}
