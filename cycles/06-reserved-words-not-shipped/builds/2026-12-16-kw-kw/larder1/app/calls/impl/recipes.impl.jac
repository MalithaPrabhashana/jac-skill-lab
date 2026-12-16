impl list_recipes -> list[RecipeCard] {
    return recipe_cards();
}

impl create_recipe(form: RecipeForm) -> RecipeCard {
    return recipe_card(make_recipe(form));
}

impl recipe_detail(id: str) -> RecipeDetail {
    return recipe_detail_of(find_recipe(id));
}

impl update_recipe(form: RecipeForm) -> RecipeDetail {
    return recipe_detail_of(edit_recipe(form));
}

impl delete_recipe(id: str) -> list[RecipeCard] {
    unplan_recipe(find_recipe(id));
    drop_recipe(id);
    return recipe_cards();
}

impl set_use(recipe_id: str, kind: str, target_id: str, qty: float) -> RecipeDetail {
    r = find_recipe(recipe_id);
    add_use(r, kind, target_id, qty);
    return recipe_detail_of(r);
}

impl remove_use(recipe_id: str, kind: str, target_id: str) -> RecipeDetail {
    r = find_recipe(recipe_id);
    take_use(r, kind, target_id);
    return recipe_detail_of(r);
}

impl use_options(recipe_id: str) -> UseOptions {
    return use_options_for(find_recipe(recipe_id));
}
