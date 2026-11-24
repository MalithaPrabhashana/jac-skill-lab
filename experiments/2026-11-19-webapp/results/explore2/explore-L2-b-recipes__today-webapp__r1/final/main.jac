"""Recipe book - Entry Point.

File-based routing (pages/) supplies the routes; this just renders them.
"""

import from store { Recipe, list_recipes, get_recipe, create_recipe }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
