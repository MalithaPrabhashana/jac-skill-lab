import from store { Recipe, Share, add_recipe, list_my_recipes, update_recipe, delete_recipe, share_recipe, list_shared_recipes, unshare_recipe }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
