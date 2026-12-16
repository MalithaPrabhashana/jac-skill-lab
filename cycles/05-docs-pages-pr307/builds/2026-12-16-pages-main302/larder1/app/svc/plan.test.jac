test "the shopping list expands used recipes and adds quantities up" {
    flour = root ++> Ingredient(name="Flour S", unit="g", price=0.002, allergens=["gluten"]);
    oil = root ++> Ingredient(name="Oil S", unit="ml", price=0.01, allergens=[]);
    dough = root ++> Recipe(name="Dough S", servings=4);
    pizza = root ++> Recipe(name="Pizza S", servings=2);
    bread = root ++> Recipe(name="Bread S", servings=1);
    dough +>:UsesIngredient(qty=400.0):+> flour;
    dough +>:UsesIngredient(qty=20.0):+> oil;
    pizza +>:UsesRecipe(servings=2.0):+> dough;
    pizza +>:UsesIngredient(qty=10.0):+> oil;
    bread +>:UsesIngredient(qty=100.0):+> flour;
    assert add_to_plan(0, jid(pizza), 4.0).ok;
    assert add_to_plan(3, jid(bread), 2.0).ok;
    assert not add_to_plan(9, jid(bread), 2.0).ok;
    shop = shopping_list();
    assert shop.meals == 2;
    byname = {l.name: l for l in shop.lines};
    assert abs(byname["Flour S"].qty - 600.0) < 0.000001;
    assert abs(byname["Oil S"].qty - 40.0) < 0.000001;
    assert byname["Flour S"].recipes == ["Bread S", "Pizza S"];
    assert abs(shop.total - 1.6) < 0.000001;
}
