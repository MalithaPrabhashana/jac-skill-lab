test "expanding a planned recipe scales every used recipe and adds up each ingredient" {
    flour = Ingredient(name="Flour", unit="g", price=0.002);
    cheese = Ingredient(name="Cheese", unit="g", price=0.01);
    dough = Recipe(name="Dough", servings=2);
    pizza = Recipe(name="Pizza", servings=2);
    dough +>:UsesIngredient(qty=400.0):+> flour;
    pizza +>:UsesRecipe(qty=1.0):+> dough;
    pizza +>:UsesIngredient(qty=100.0):+> flour;
    pizza +>:UsesIngredient(qty=50.0):+> cheese;
    totals: dict[str, float] = {};
    found: dict[str, Ingredient] = {};
    dishes: dict[str, list[str]] = {};
    expand(pizza, 4.0, totals, found, dishes, "Pizza");
    assert totals[jid(flour)] == 600.0;
    assert totals[jid(cheese)] == 100.0;
    assert dishes[jid(flour)] == ["Pizza"];
}
