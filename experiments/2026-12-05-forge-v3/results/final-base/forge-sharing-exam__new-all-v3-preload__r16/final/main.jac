import from store { Recipe, add_recipe, list_recipes_for_user, get_recipe, delete_recipe, share_recipe, unshare_recipe }

def:pub app(children: any) -> JsxElement {
    <>{children}</>
}
