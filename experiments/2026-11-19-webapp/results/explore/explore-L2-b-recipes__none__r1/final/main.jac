"""recipes - Entry Point.

Combines the server-side recipe API with the client-side UI.
"""

import from recipes { Recipe, ListRecipes, GetRecipe, CreateRecipe }

# Client-side UI

import from .frontend { app as ClientApp }

def:pub app -> JsxElement {
    <ClientApp/>
}
