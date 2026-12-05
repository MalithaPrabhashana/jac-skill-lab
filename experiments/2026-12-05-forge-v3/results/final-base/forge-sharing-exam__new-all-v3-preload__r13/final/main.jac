import from store {
    Recipe, add_recipe, list_recipes, remove_recipe, get_recipe,
    share_recipe, unshare_recipe, get_shared_with_me, get_shared_recipe_info
}

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
