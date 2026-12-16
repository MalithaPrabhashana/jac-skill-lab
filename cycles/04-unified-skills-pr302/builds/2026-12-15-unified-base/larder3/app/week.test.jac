test "the shopping list expands used recipes and adds quantities up per ingredient" {
    flour = add_ingredient("Week flour", "g", 0.002, ["gluten"]);
    milk = add_ingredient("Week milk", "ml", 0.001, ["dairy"]);
    batter = create_recipe("Week batter", 4, []);
    set_use(batter.id, "ingredient", flour.id, 200.0);
    set_use(batter.id, "ingredient", milk.id, 400.0);
    pancakes = create_recipe("Week pancakes", 2, []);
    set_use(pancakes.id, "recipe", batter.id, 2.0);
    set_use(pancakes.id, "ingredient", milk.id, 50.0);
    add_meal(0, pancakes.id, 4);
    plan = add_meal(3, batter.id, 2);
    assert len(plan) == 2;
    s = shopping_list();
    got = {l.name: l.qty for l in s.lines};
    assert abs(got["Week flour"] - 300.0) < 0.0001;
    assert abs(got["Week milk"] - 700.0) < 0.0001;
    assert abs(s.total - (300.0 * 0.002 + 700.0 * 0.001)) < 0.0001;
}

test "a meal whose recipe is deleted leaves the plan" {
    soup = create_recipe("Gone soup", 1, []);
    before = len(get_plan());
    add_meal(1, soup.id, 1);
    delete_recipe(soup.id);
    assert len(get_plan()) == before;
}

test "what is ticked off the shopping list is kept" {
    oil = add_ingredient("Tick oil", "ml", 0.01, []);
    dish = create_recipe("Tick dish", 1, []);
    set_use(dish.id, "ingredient", oil.id, 10.0);
    add_meal(2, dish.id, 1);
    mark_got(oil.id, True);
    assert len([root --> [?:Basket]]) == 1, f"baskets {len([root --> [?:Basket]])}";
    assert oil.id in my_basket().got, f"basket holds {my_basket().got}";
    got = {l.name: l.got for l in shopping_list().lines};
    assert got["Tick oil"];
    mark_got(oil.id, False);
    got = {l.name: l.got for l in shopping_list().lines};
    assert not got["Tick oil"];
}
