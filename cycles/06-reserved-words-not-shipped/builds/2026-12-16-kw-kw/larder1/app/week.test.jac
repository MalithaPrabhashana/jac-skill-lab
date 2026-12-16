test "the shopping list adds up every planned meal, sub-recipes expanded" {
    rice = root ++> Ingredient(name="Week rice", unit="g", price=0.004);
    oil = root ++> Ingredient(name="Week oil", unit="ml", price=0.01);
    sauce = root ++> Recipe(name="Week sauce", servings=4);
    sauce +>:UsesIngredient(qty=40.0):+> oil;
    bowl = root ++> Recipe(name="Week bowl", servings=2);
    bowl +>:UsesIngredient(qty=150.0):+> rice;
    bowl +>:UsesRecipe(qty=2.0):+> sauce;
    plan_meal("Monday", jid(bowl), 4);
    plan_meal("Friday", jid(bowl), 2);
    shop = shopping_for(planned());
    by_name = {l.name: l.qty for l in shop.lines};
    assert abs(by_name["Week rice"] - 450.0) < 1e-9;
    assert abs(by_name["Week oil"] - 60.0) < 1e-9;
    assert abs(shop.total - (450.0 * 0.004 + 60.0 * 0.01)) < 1e-9;
}

test "a meal can't be planned on a day that isn't one" {
    soup = root ++> Recipe(name="Week soup", servings=1);
    said = "";
    try {
        plan_meal("Someday", jid(soup), 1);
    } except RemoteRejected as err {
        said = err.detail;
    }
    assert said == "Pick a day of the week.";
}
