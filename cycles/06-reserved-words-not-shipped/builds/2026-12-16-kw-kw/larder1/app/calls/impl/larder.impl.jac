impl list_ingredients -> list[IngredientView] {
    return ingredient_views();
}

impl save_ingredient(form: IngredientForm) -> IngredientView {
    saved = edit_ingredient(form);
    views = [v for v in ingredient_views() if v.id == jid(saved)];
    return views[0];
}

impl delete_ingredient(id: str) -> list[IngredientView] {
    drop_ingredient(id);
    return ingredient_views();
}
