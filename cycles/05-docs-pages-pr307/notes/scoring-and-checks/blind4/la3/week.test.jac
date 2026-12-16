test "the shopping list expands used recipes and adds quantities up per ingredient" {
    flour = root ++> Ingredient(name="Flour", unit="g", price=0.002, allergens=["gluten"]);
    cheese = root ++> Ingredient(name="Cheese", unit="g", price=0.02, allergens=["dairy"]);
    dough = root ++> Recipe(name="Dough", servings=4);
    dough +>:UsesIngredient(quantity=400.0):+> flour;
    pizza = root ++> Recipe(name="Pizza", servings=2);
    pizza +>:UsesRecipe(servings=2.0):+> dough;
    pizza +>:UsesIngredient(quantity=100.0):+> cheese;
    bread = root ++> Recipe(name="Bread", servings=1);
    bread +>:UsesIngredient(quantity=250.0):+> flour;

    assert add_meal("Monday", jid(pizza), 4.0).ok;
    assert add_meal("Friday", jid(bread), 1.0).ok;
    assert add_meal("Funday", jid(bread), 1.0).ok == False;
    assert add_meal("Monday", jid(pizza), 0.0).ok == False;

    days = [m.day for m in plan()];
    assert days == ["Monday", "Friday"];

    shop = shopping_list();
    assert shop.meals == 2;
    got = {s.name: s for s in shop.items};
    assert abs(got["Flour"].quantity - 650.0) < 1e-9;
    assert abs(got["Cheese"].quantity - 200.0) < 1e-9;
    assert sorted(got["Flour"].recipes) == ["Bread", "Pizza"];
    assert abs(shop.total - (650.0 * 0.002 + 200.0 * 0.02)) < 1e-9;

    monday = [m for m in plan() if m.day == "Monday"][0];
    assert change_meal(monday.id, 2.0).ok;
    assert abs({s.name: s for s in shopping_list().items}["Cheese"].quantity - 100.0) < 1e-9;
    assert remove_meal(monday.id).ok;
    assert [m.day for m in plan()] == ["Friday"];
    assert clear_week().ok;
    assert shopping_list().items == [];
}
