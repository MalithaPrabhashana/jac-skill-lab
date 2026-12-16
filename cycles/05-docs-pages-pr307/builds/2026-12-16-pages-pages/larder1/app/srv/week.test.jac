test "the shopping list expands used recipes and adds quantities per ingredient" {
    flour = save_ingredient("", "Week flour", "g", 0.002, ["gluten"]).id;
    milk = save_ingredient("", "Week milk", "ml", 0.001, ["dairy"]).id;
    base = save_recipe("", "Week base", 2, []).id;
    top = save_recipe("", "Week top", 4, []).id;
    add_use(base, flour, 200.0);
    add_use(top, base, 2.0);
    add_use(top, milk, 400.0);
    assert plan_meal(0, top, 4.0).ok;
    assert plan_meal(2, top, 2.0).ok;
    assert plan_meal(3, base, 1.0).ok;
    got = shopping_list();
    assert got.meals == 3;
    by_name = {l.name: l for l in got.lines};
    assert abs(by_name["Week flour"].quantity - 400.0) < 0.0001;
    assert abs(by_name["Week milk"].quantity - 600.0) < 0.0001;
    assert by_name["Week flour"].recipes == ["Week top", "Week base"];
    assert abs(got.total - (400.0 * 0.002 + 600.0 * 0.001)) < 0.0001;
}

test "a meal can be taken off the plan, and the plan cleared" {
    r = save_recipe("", "Week solo", 1, []).id;
    slot = plan_meal(5, r, 1.0).id;
    assert slot in [v.id for v in week_plan()];
    assert unplan(slot).ok;
    assert slot not in [v.id for v in week_plan()];
    assert not plan_meal(7, r, 1.0).ok;
    assert clear_week().ok;
    assert week_plan() == [];
}
