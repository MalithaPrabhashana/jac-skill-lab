import from store { Profile, Recipe, ensure_profile, find_root_by_username, add_recipe, list_recipes, get_recipe, update_recipe, delete_recipe, share_recipe, unshare_recipe, shared_with_me, get_any_recipe, can_edit_recipe }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
