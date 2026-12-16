test "the shopping expansion scales and adds up per ingredient" {
    rice = root ++> Ingredient(name="S rice", unit="g", price=0.01, allergens=[]);
    base = root ++> Recipe(name="S base", servings=2);
    base +>:UsesIngredient(qty=100.0):+> rice;
    bowl = root ++> Recipe(name="S bowl", servings=1);
    bowl +>:UsesIngredient(qty=50.0):+> rice;
    bowl +>:UsesRecipe(qty=1.0):+> base;
    need: dict[str, float] = {};
    found: dict[str, Ingredient] = {};
    used: dict[str, list[str]] = {};
    expand(bowl, 2.0, "S bowl", need, found, used);
    assert need[jid(rice)] == 200.0;
    assert used[jid(rice)] == ["S bowl"];
}
