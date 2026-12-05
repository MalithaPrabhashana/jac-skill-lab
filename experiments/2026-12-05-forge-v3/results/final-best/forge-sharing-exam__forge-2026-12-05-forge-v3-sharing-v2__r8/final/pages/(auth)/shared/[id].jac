import from "@jac/runtime" { Link, useParams }
import from store { Recipe, get_shared_recipes }

def:pub SharedRecipeDetail -> JsxPage {
    has recipe: Recipe | None = None;

    params = useParams();
    recipe_id: str = params["id"];

    can with [recipe_id] entry { load(); }

    async def load {
        all_shared = await get_shared_recipes();
        for r in all_shared {
            if jid(r) == recipe_id {
                recipe = r;
                break;
            }
        }
    }

    <div>
        {recipe and <div>
            <h1>{recipe.title}</h1>
            <h2>Ingredients</h2>
            <p>{recipe.ingredients}</p>
            <h2>Instructions</h2>
            <p>{recipe.instructions}</p>
            <Link to="/">Back to Recipes</Link>
        </div>}
        {not recipe and <p>Recipe not found</p>}
    </div>
}
