test "cost per serving adds up through a used recipe" {
    flour = root ++> Ingredient(name="Flour", unit="g", price=0.002, allergens=["gluten"]);
    butter = root ++> Ingredient(name="Butter", unit="g", price=0.01, allergens=["dairy"]);
    sauce = add_recipe("Sauce", 4, ["Melt", "Stir"]);
    use_ingredient(sauce, butter, 40.0);
    use_ingredient(sauce, flour, 40.0);
    pie = add_recipe("Pie", 2, []);
    use_recipe(pie, sauce, 2.0);
    use_ingredient(pie, flour, 100.0);
    assert abs(total_cost(sauce) - 0.48) < 1e-9;
    assert abs(total_cost(pie) - (0.24 + 0.2)) < 1e-9;
    assert allergens_of(pie) == ["gluten", "dairy"];
    assert chains(pie, "dairy") == [["Sauce", "Butter"]];
    assert [l.name for l in used_in(sauce)] == ["Pie"];
}

test "a use that would make a loop is refused, naming the loop" {
    a = add_recipe("Alpha", 1, []);
    b = add_recipe("Beta", 1, []);
    c = add_recipe("Gamma", 1, []);
    use_recipe(a, b, 1.0);
    use_recipe(b, c, 1.0);
    said = "";
    try {
        use_recipe(c, a, 1.0);
    } except RemoteRejected as e {
        said = e.detail;
    }
    assert said == "That would make a loop: Gamma → Alpha → Beta → Gamma.";
    assert [(l.name, l.depth) for l in used_in(c)] == [("Beta", 1), ("Alpha", 2)];
}
