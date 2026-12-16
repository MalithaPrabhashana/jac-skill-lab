test "a planned dish expands its used recipes and adds quantities per ingredient" {
    flour = root ++> Ingredient(name="Flour", unit="g", price=0.002);
    egg = root ++> Ingredient(name="Egg", unit="piece", price=0.3);
    dough = root ++> Recipe(name="Dough", servings=4);
    dough +>:UsesIngredient(qty=400.0):+> flour;
    dough +>:UsesIngredient(qty=4.0):+> egg;
    pie = root ++> Recipe(name="Pie", servings=2);
    pie +>:UsesRecipe(qty=2.0):+> dough;
    pie +>:UsesIngredient(qty=1.0):+> egg;
    need: dict[str, float] = {};
    found: dict[str, Ingredient] = {};
    users: dict[str, list[str]] = {};
    expand(pie, 3.0, need, found, users, "Pie");
    expand(dough, 0.5, need, found, users, "Dough");
    assert need[jid(flour)] == 400.0 * 1.5 + 200.0;
    assert need[jid(egg)] == 4.0 * 1.5 + 3.0 + 2.0;
    assert users[jid(egg)] == ["Pie", "Dough"];
}
