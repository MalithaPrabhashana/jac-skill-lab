test "the shopping list expands used recipes and adds quantities per ingredient" {
    flour = root ++> Ingredient(name="Flour", unit="g", price=0.002, allergens=["gluten"]);
    egg = root ++> Ingredient(name="Egg", unit="piece", price=0.3, allergens=["egg"]);
    dough = root ++> Recipe(name="Dough", servings=4);
    dough +>:UsesIngredient(qty=400.0):+> flour;
    pasta = root ++> Recipe(name="Pasta", servings=2);
    pasta +>:UsesRecipe(servings=2.0):+> dough;
    pasta +>:UsesIngredient(qty=2.0):+> egg;
    cake = root ++> Recipe(name="Cake", servings=8);
    cake +>:UsesIngredient(qty=200.0):+> flour;
    cake +>:UsesIngredient(qty=4.0):+> egg;
    assert add_to_plan("Monday", jid(pasta), 4.0).ok;
    assert add_to_plan("Friday", jid(cake), 4.0).ok;
    assert not add_to_plan("Someday", jid(cake), 4.0).ok;
    assert not add_to_plan("Monday", jid(cake), 0.0).ok;
    got = shopping_list();
    by_name = {x.name: x for x in got.lines};
    assert got.meals == 2;
    assert abs(by_name["Flour"].qty - (400.0 + 100.0)) < 0.000001;
    assert abs(by_name["Egg"].qty - (4.0 + 2.0)) < 0.000001;
    assert abs(got.total - (500.0 * 0.002 + 6.0 * 0.3)) < 0.000001;
    plan = list_plan();
    monday = [p for p in plan if p.day == "Monday"][0];
    assert set_plan_servings(monday.id, 2.0).ok;
    assert abs(shopping_list().total - (300.0 * 0.002 + 4.0 * 0.3)) < 0.000001;
    assert remove_from_plan(monday.id).ok;
    assert len(list_plan()) == 1;
}
