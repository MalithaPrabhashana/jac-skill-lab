test "the shopping list expands used recipes and adds quantities per ingredient" {
    flour = root ++> Ingredient(name="Flour", unit="g", price=0.002, allergens=["gluten"]);
    milk = root ++> Ingredient(name="Milk", unit="ml", price=0.001);
    sauce = root ++> Recipe(name="Sauce", servings=4);
    sauce +>:Uses(qty=40.0):+> flour;
    sauce +>:Uses(qty=400.0):+> milk;
    bake = root ++> Recipe(name="Bake", servings=2);
    bake +>:Uses(qty=2.0):+> sauce;
    bake +>:Uses(qty=100.0):+> flour;
    assert add_to_plan("Monday", jid(bake), 4.0).ok;
    assert add_to_plan("Friday", jid(sauce), 2.0).ok;
    assert not add_to_plan("Someday", jid(sauce), 2.0).ok;
    s = shopping_list();
    got = {l.name: l.qty for l in s.lines};
    assert s.meals == 2;
    assert abs(got["Flour"] - 260.0) < 1e-9;
    assert abs(got["Milk"] - 600.0) < 1e-9;
    assert abs(s.total - (0.52 + 0.6)) < 1e-9;
    assert [p.day for p in list_plan()] == ["Monday", "Friday"];
}
