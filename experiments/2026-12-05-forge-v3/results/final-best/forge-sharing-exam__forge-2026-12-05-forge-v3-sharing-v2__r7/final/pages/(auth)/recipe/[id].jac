import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Recipe, get_recipe, remove_recipe, share_recipe, unshare_recipe, is_recipe_owner }

def:pub RecipePage -> JsxPage {
    has recipe: Recipe | None = None,
        shareUsername: str = "",
        sharedWith: list[str] = [],
        error: str = "",
        success: str = "";

    params = useParams();
    recipeId: str = params["id"];
    nav = useNavigate();

    can with [recipeId] entry { load(); }

    async def load {
        recipe = await get_recipe(recipeId);
        if recipe is None {
            error = "Recipe not found";
        }
    }

    async def deleteRecipe {
        ok: bool = False;
        ok = await remove_recipe(recipeId);
        if ok {
            nav("/");
        }
    }

    async def doShare {
        ok: bool = False;
        ok = await share_recipe(recipeId, shareUsername);
        if ok {
            success = "Recipe shared with " + shareUsername;
            shareUsername = "";
            await load();
        } else {
            error = "Failed to share recipe";
        }
    }

    async def doUnshare(username: str) {
        ok: bool = False;
        ok = await unshare_recipe(recipeId, username);
        if ok {
            success = "Sharing stopped";
            await load();
        } else {
            error = "Failed to stop sharing";
        }
    }

    <div>
        <Link to="/" style={{"textDecoration": "none", "color": "#0066cc"}}>← Back to Recipes</Link>

        {recipe and <div style={{"marginTop": "20px"}}>
            <h1>{recipe.title}</h1>

            <div style={{"marginBottom": "30px", "padding": "15px", "backgroundColor": "#f9f9f9", "borderRadius": "8px"}}>
                <h3>Ingredients</h3>
                <pre style={{"whiteSpace": "pre-wrap", "wordWrap": "break-word"}}>{recipe.ingredients}</pre>
            </div>

            <div style={{"marginBottom": "30px", "padding": "15px", "backgroundColor": "#f9f9f9", "borderRadius": "8px"}}>
                <h3>Instructions</h3>
                <pre style={{"whiteSpace": "pre-wrap", "wordWrap": "break-word"}}>{recipe.instructions}</pre>
            </div>

            {recipe.owner_id == jid(root) and <div style={{"marginBottom": "30px", "padding": "15px", "border": "1px solid #ddd", "borderRadius": "8px"}}>
                <h3>Share Recipe</h3>
                <div style={{"marginBottom": "10px"}}>
                    <input placeholder="Username" value={shareUsername}
                        onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}
                        style={{"width": "200px", "padding": "8px", "marginRight": "10px"}}/>
                    <button onClick={lambda { doShare(); }}
                        style={{"padding": "8px 16px", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                        Share
                    </button>
                </div>
                {success and <p style={{"color": "green"}}>{success}</p>}
                {error and <p style={{"color": "red"}}>{error}</p>}
            </div>}

            {recipe.owner_id == jid(root) and <div style={{"marginBottom": "30px"}}>
                <button onClick={lambda { deleteRecipe(); }}
                    style={{"padding": "8px 16px", "backgroundColor": "#dc3545", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                    Delete Recipe
                </button>
            </div>}
        </div>}

        {recipe is None and error and <p style={{"color": "red"}}>{error}</p>}
    </div>
}
