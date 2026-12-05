import from store {
    Recipe, add_recipe, list_my_recipes, list_shared_recipes,
    get_recipe, update_recipe, delete_recipe, share_recipe, unshare_recipe
}

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
