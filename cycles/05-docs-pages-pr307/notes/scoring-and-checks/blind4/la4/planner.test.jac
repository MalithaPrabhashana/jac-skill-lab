test "the shopping list expands used recipes and adds quantities up per ingredient" {
    flour = root ++> Ingredient(name="p-flour", unit="g", price=0.002, allergens=["gluten"]);
    egg = root ++> Ingredient(name="p-egg", unit="piece", price=0.3);
    dough = root ++> Recipe(name="p-dough", servings=4);
    use_ingredient(dough, flour, 400.0);
    use_ingredient(dough, egg, 4.0);
    pie = root ++> Recipe(name="p-pie", servings=2);
    use_recipe(pie, dough, 2.0);
    use_ingredient(pie, egg, 1.0);
    w = my_week();
    w +>:Planned(day=0, servings=4.0):+> pie;
    w +>:Planned(day=2, servings=2.0):+> dough;
    s = shopping_list();
    by_name = {l.name: l for l in s.lines};
    assert abs(by_name["p-flour"].quantity - 600.0) < 1e-9;
    assert abs(by_name["p-egg"].quantity - 8.0) < 1e-9;
    assert by_name["p-egg"].dishes == ["p-pie", "p-dough"];
    assert s.meals == 2;
    plan = week_plan(w);
    assert abs(s.total_cost - plan.total_cost) < 1e-9;
    assert abs(s.total_cost - 3.6) < 1e-9;
}
