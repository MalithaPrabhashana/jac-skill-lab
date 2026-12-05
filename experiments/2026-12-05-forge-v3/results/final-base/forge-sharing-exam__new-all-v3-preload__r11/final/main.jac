import from store { Recipe, add_recipe, list_my_recipes, delete_recipe, get_recipe, share_recipe, unshare_recipe }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
