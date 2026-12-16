test "the shopping list expands used recipes and adds quantities up per ingredient" {
    flour = save_ingredient("", "Plan flour", "g", 0.002, ["gluten"]);
    milk = save_ingredient("", "Plan milk", "ml", 0.001, ["dairy"]);
    sauce = save_recipe("", "Plan sauce", 4, []);
    use_ingredient(sauce.id, milk.id, 400.0);
    use_ingredient(sauce.id, flour.id, 40.0);
    bake = save_recipe("", "Plan bake", 2, []);
    use_ingredient(bake.id, flour.id, 200.0);
    use_recipe(bake.id, sauce.id, 2.0);
    plan_meal("Monday", bake.id, 4.0);
    week = plan_meal("Friday", sauce.id, 2.0);
    assert [len(d.meals) for d in week.days] == [1, 0, 0, 0, 1, 0, 0];
    shop = shopping_list();
    by_name = {l.name: l.qty for l in shop.lines};
    assert by_name["Plan flour"] == 400.0 + 40.0 + 20.0;
    assert by_name["Plan milk"] == 400.0 + 200.0;
    assert abs(shop.total - week.total) < 1e-9;
    assert shop.meals == 2;
}
