import from store { Recipe, add_recipe, list_recipes, get_recipe, share_recipe, unshare_recipe, delete_recipe }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
