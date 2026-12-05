import from store { Profile, Recipe, ensure_profile, add_recipe, list_my_recipes, get_recipe, update_recipe, delete_recipe, share_recipe, unshare_recipe, list_shared_with_me }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
