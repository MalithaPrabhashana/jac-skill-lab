test "the shopping list expands used recipes and adds quantities per ingredient" {
    flour = make_ingredient("S Flour", "g", 0.002, ["gluten"]);
    tomato = make_ingredient("S Tomato", "g", 0.004, []);
    dough = make_recipe("S Dough", 2, []);
    connect_use(dough, "ingredient", jid(flour), 500.0);
    sauce = make_recipe("S Sauce", 4, []);
    connect_use(sauce, "ingredient", jid(tomato), 400.0);
    pizza = make_recipe("S Pizza", 4, []);
    connect_use(pizza, "recipe", jid(dough), 2.0);
    connect_use(pizza, "recipe", jid(sauce), 1.0);
    connect_use(pizza, "ingredient", jid(flour), 20.0);
    add_to_plan("Mon", jid(pizza), 8);
    add_to_plan("Wed", jid(sauce), 2);
    plan = add_to_plan("Mon", jid(pizza), 0 + 4);
    assert [(p.day, p.servings) for p in plan] == [("Mon", 12), ("Wed", 2)];
    shop = shopping_list();
    got = {l.name: l.qty for l in shop.lines};
    assert abs(got["S Flour"] - 1560.0) < 1e-9;
    assert abs(got["S Tomato"] - 500.0) < 1e-9;
    assert shop.meals == 2;
    assert abs(shop.total - sum([p.cost for p in plan])) < 1e-9;
    clear_plan();
    assert len(get_plan()) == 0;
}
