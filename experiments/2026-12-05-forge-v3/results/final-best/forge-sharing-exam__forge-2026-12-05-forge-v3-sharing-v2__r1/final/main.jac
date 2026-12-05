import from store { Recipe, add_recipe, list_recipes, delete_recipe, get_recipe, update_recipe, ensure_profile }
import from sharing { share_recipe, unshare_recipe, shared_with_me }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
