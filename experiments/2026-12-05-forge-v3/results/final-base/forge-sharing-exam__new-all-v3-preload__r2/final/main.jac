import from store { Recipe, add_recipe, get_recipes, share_recipe, unshare_recipe, delete_recipe }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
