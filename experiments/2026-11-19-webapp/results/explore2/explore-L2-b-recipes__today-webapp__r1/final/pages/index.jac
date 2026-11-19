"""/ - lists every recipe title as a link to its page."""

import from "@jac/runtime" { Link }
import from store { Recipe, list_recipes }

def:pub RecipesIndex -> JsxPage {
    has recipes: list[Recipe] = [];
    has loading: bool = True;

    async def load {
        recipes = await list_recipes();
        loading = False;
    }

    can with entry {
        load();
    }

    if loading {
        return <p>Loading...</p>;
    }

    return <div>
        <h1>Recipes</h1>
        <ul>
            {[
                <li key={jid(r)}><Link to={f"/recipes/{jid(r)}"}>{r.title}</Link></li>
                for r in recipes
            ]}
        </ul>
    </div>;
}
