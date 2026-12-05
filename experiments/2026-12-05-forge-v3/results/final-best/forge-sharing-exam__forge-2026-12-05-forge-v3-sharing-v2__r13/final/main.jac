import from store {
    Recipe, Profile,
    ensure_profile, add_recipe, list_recipes, remove_recipe,
    get_recipe, find_own_recipe, share_recipe, unshare_recipe,
    list_shared, is_my_recipe
}

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
