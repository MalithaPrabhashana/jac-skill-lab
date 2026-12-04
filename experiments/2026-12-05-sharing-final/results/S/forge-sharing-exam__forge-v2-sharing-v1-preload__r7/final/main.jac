import from store {
    Recipe, Profile,
    add_recipe, list_recipes, update_recipe, delete_recipe, get_recipe,
    share_recipe, unshare_recipe, shared_with_me, ensure_profile
}

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
