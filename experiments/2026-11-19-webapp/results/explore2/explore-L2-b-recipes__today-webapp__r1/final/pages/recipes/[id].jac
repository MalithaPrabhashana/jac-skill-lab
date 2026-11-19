"""/recipes/:id - one recipe: title, ingredients list, steps text, Back link."""

import from "@jac/runtime" { Link, useParams }
import from store { Recipe, get_recipe }

def:pub RecipeDetail -> JsxPage {
    has recipe: Recipe | None = None;
    has loading: bool = True;

    params = useParams();
    id = params["id"];

    async def load -> None {
        if not id {
            loading = False;
            return;
        }
        recipe = await get_recipe(id);
        loading = False;
    }

    can with entry {
        load();
    }

    if loading {
        return <p>Loading...</p>;
    }
    if not recipe {
        return <div>
            <p>Recipe not found.</p>
            <Link to="/">Back</Link>
        </div>;
    }

    return <div>
        <h1>{recipe.title}</h1>
        <h2>Ingredients</h2>
        <ul>
            {[<li key={idx}>{ing}</li> for (idx, ing) in enumerate(recipe.ingredients)]}
        </ul>
        <h2>Steps</h2>
        <p>{recipe.steps}</p>
        <Link to="/">Back</Link>
    </div>;
}
