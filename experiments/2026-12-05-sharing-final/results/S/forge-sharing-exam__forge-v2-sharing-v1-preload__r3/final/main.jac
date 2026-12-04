import from store {
    add_recipe, list_recipes, get_recipe, update_recipe, delete_recipe
}

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
