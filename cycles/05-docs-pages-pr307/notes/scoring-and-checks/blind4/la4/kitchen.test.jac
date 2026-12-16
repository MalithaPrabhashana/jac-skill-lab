test "cost per serving goes through recipes inside recipes" {
    flour = root ++> Ingredient(name="t-flour", unit="g", price=0.002, allergens=["gluten"]);
    milk = root ++> Ingredient(name="t-milk", unit="ml", price=0.001, allergens=["dairy"]);
    tomato = root ++> Ingredient(name="t-tomato", unit="piece", price=0.5);
    dough = root ++> Recipe(name="t-dough", servings=2);
    sauce = root ++> Recipe(name="t-sauce", servings=4);
    pizza = root ++> Recipe(name="t-pizza", servings=2);
    use_ingredient(dough, flour, 500.0);
    use_ingredient(sauce, tomato, 4.0);
    use_ingredient(sauce, milk, 100.0);
    use_recipe(pizza, dough, 2.0);
    use_recipe(pizza, sauce, 1.0);
    memo: dict[str, float] = {};
    assert abs(batch_cost(dough, memo) - 1.0) < 1e-9;
    assert abs(serving_cost(sauce, memo) - 0.525) < 1e-9;
    assert abs(serving_cost(pizza, memo) - 0.7625) < 1e-9;
    assert allergens_of(pizza) == ["gluten", "dairy"];
    d = detail(pizza);
    gluten = [a for a in d.allergens if a.allergen == "gluten"][0];
    assert gluten.sources[0].via == "t-dough";
    assert gluten.sources[0].ingredient == "t-flour";
}

test "a recipe can't contain itself at any depth" {
    a = root ++> Recipe(name="t-a", servings=1);
    b = root ++> Recipe(name="t-b", servings=1);
    c = root ++> Recipe(name="t-c", servings=1);
    use_recipe(a, b, 1.0);
    use_recipe(b, c, 1.0);
    said = "";
    try {
        use_recipe(c, a, 1.0);
    } except RemoteRejected as e {
        said = e.detail;
    }
    assert "t-c → t-a → t-b → t-c" in said;
    try {
        use_recipe(a, a, 1.0);
    } except RemoteRejected as e {
        said = e.detail;
    }
    assert "can't use itself" in said;
}

test "used in lists every recipe above, directly or not" {
    base = root ++> Recipe(name="t-stock", servings=1);
    mid = root ++> Recipe(name="t-gravy", servings=1);
    top = root ++> Recipe(name="t-roast", servings=1);
    use_recipe(mid, base, 1.0);
    use_recipe(top, mid, 1.0);
    found = users_of(base);
    assert [u.name for u in found] == ["t-gravy", "t-roast"];
    assert found[1].depth == 2;
    assert found[1].path == ["t-roast", "t-gravy", "t-stock"];
}
