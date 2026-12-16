test "the shopping list expands used recipes and adds quantities per ingredient" {
    flour = root ++> Ingredient(name="P flour", unit="g", price=0.01, allergens=[]);
    base = root ++> Recipe(name="P base", servings=2, steps=[]);
    base +>:UsesIngredient(quantity=100.0):+> flour;
    pizza = root ++> Recipe(name="P pizza", servings=4, steps=[]);
    pizza +>:UsesRecipe(servings=2.0):+> base;
    pizza +>:UsesIngredient(quantity=20.0):+> flour;
    assert add_to_plan("Monday", jid(pizza), 8.0).ok;
    assert add_to_plan("Tuesday", jid(base), 1.0).ok;
    assert not add_to_plan("Someday", jid(base), 1.0).ok;
    found = shopping_list();
    assert found.planned == 2;
    assert len(found.items) == 1;
    assert abs(found.items[0].quantity - 290.0) < 0.000001;
    assert abs(found.total - 2.9) < 0.000001;
    assert found.items[0].dishes == ["P pizza", "P base"];
}
