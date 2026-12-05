import from store { Recipe, create_recipe, list_my_recipes, list_shared_with_me, get_recipe, share_recipe, unshare_recipe, delete_recipe }

def:pub app(children: any) -> JsxElement {
    <>{children}</>
}
