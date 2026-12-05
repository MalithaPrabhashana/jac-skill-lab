import from store {
    Recipe, RecipeSummary, RecipeView, ensure_profile, add_recipe, update_recipe,
    list_my_recipes, list_shared_with_me, get_recipe, share_recipe, unshare_recipe
}

def:pub app(children: any) -> JsxElement {
    <>{children}</>
}
