import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Recipe, get_recipe, delete_recipe, share_recipe, unshare_recipe }

def:pub RecipeDetail -> JsxPage {
    has recipe: Recipe | None = None,
        share_username: str = "",
        error: str = "",
        success: str = "";

    params = useParams();
    recipe_id: str = params["id"];
    nav = useNavigate();

    can with [recipe_id] entry { load(); }

    async def load {
        recipe = await get_recipe(recipe_id);
    }

    async def deleteRecipe {
        ok: bool = False;
        ok = await delete_recipe(recipe_id);
        if ok {
            nav("/");
        } else {
            error = "Failed to delete recipe";
        }
    }

    async def share {
        if not share_username.strip() {
            error = "Enter a username";
            return;
        }
        ok: bool = False;
        ok = await share_recipe(recipe_id, share_username);
        if ok {
            success = "Shared with " + share_username;
            share_username = "";
        } else {
            error = "Failed to share with " + share_username;
        }
    }

    async def unshare {
        if not share_username.strip() {
            error = "Enter a username";
            return;
        }
        ok: bool = False;
        ok = await unshare_recipe(recipe_id, share_username);
        if ok {
            success = "Stopped sharing with " + share_username;
            share_username = "";
        } else {
            error = "Failed to stop sharing";
        }
    }

    <div>
        {recipe and <div>
            <h1>{recipe.title}</h1>
            <h2>Ingredients</h2>
            <p>{recipe.ingredients}</p>
            <h2>Instructions</h2>
            <p>{recipe.instructions}</p>

            <section>
                <h3>Share Recipe</h3>
                <input placeholder="Username" value={share_username}
                    onChange={lambda (e: ChangeEvent) { share_username = e.target.value; }}/>
                <button onClick={lambda { share(); }}>Share</button>
                <button onClick={lambda { unshare(); }}>Stop Sharing</button>
            </section>

            <button onClick={lambda { deleteRecipe(); }}>Delete Recipe</button>
            <Link to="/">Back to Recipes</Link>

            {error and <p>{error}</p>}
            {success and <p>{success}</p>}
        </div>}
        {not recipe and <p>Recipe not found</p>}
    </div>
}
