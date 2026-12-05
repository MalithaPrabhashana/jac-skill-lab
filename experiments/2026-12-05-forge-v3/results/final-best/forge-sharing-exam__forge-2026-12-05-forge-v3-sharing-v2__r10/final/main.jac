import from store { Profile, Recipe, ensure_profile, add_recipe, list_recipes, get_recipe, delete_recipe, update_recipe, share_recipe, unshare_recipe, shared_with_me }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
