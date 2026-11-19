"""Single recipe page: title, ingredient list, and steps."""

import from 'react-router-dom' { Link, useParams }
import from recipes { Recipe, GetRecipe }

def:pub RecipeDetailPage -> JsxElement {
    has recipe: (Recipe | None) = None,
        loaded: bool = False;

    params = useParams();
    recipeId = params["id"];

    can with entry {
        loadRecipe();
    }

    async def loadRecipe -> None;

    if not loaded {
        return <p>Loading...</p>;
    }
    if recipe is None {
        return <p>Recipe not found. <Link to="/">Back</Link></p>;
    }
    <div
        style={{
            "maxWidth": "600px",
            "margin": "2rem auto",
            "padding": "0 1rem",
            "fontFamily": "system-ui, -apple-system, sans-serif"
        }}
    >
        <h1>{recipe.title}</h1>
        <h2>Ingredients</h2>
        <ul>
            {[<li key={idx}>{ing}</li> for (idx, ing) in enumerate(recipe.ingredients)]}
        </ul>
        <h2>Steps</h2>
        <p style={{"whiteSpace": "pre-wrap"}}>{recipe.steps}</p>
        <p><Link to="/">Back</Link></p>
    </div>
}

impl RecipeDetailPage.loadRecipe -> None {
    result = root spawn GetRecipe(id=recipeId);
    if result.reports {
        recipe = result.reports[0];
    }
    loaded = True;
}
