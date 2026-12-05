import from store { Profile, Recipe, ensure_profile, add_recipe, list_recipes, get_recipe, remove_recipe, share_recipe, unshare_recipe, is_recipe_owner }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
