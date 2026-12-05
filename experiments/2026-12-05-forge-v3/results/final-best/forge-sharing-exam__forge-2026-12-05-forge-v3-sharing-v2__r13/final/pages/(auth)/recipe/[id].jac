import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Recipe, get_recipe, is_my_recipe, remove_recipe, share_recipe, unshare_recipe }

def:pub RecipePage -> JsxPage {
    has recipe: Recipe | None = None,
        isMine: bool = False,
        shareUsername: str = "",
        error: str = "",
        success: str = "";

    params = useParams();
    recipeId: str = params["id"];
    nav = useNavigate();

    can with [recipeId] entry { load(); }

    async def load {
        recipe = await get_recipe(recipeId);
        isMine = await is_my_recipe(recipeId);
        shareUsername = "";
        error = "";
        success = "";
    }

    async def share(e: FormEvent) {
        e.preventDefault();
        if not shareUsername.strip() {
            error = "Enter a username";
            return;
        }
        ok: bool = False;
        ok = await share_recipe(recipeId, shareUsername);
        if not ok {
            error = "Failed to share. User may not exist.";
            return;
        }
        success = "Recipe shared with " + shareUsername;
        shareUsername = "";
        error = "";
    }

    async def unshare(username: str) {
        ok: bool = False;
        ok = await unshare_recipe(recipeId, username);
        if ok {
            success = "Stopped sharing with " + username;
            await load();
        }
    }

    async def deleteRecipe {
        ok: bool = False;
        ok = await remove_recipe(recipeId);
        if ok { nav("/"); }
    }

    <div>
        {<div>
            <Link to="/" style={{"textDecoration": "none", "color": "#0066cc", "marginBottom": "20px", "display": "block"}}>← Back to recipes</Link>

            <h1>{recipe.title}</h1>

            <section style={{"marginBottom": "30px"}}>
                <h2>Ingredients</h2>
                <ul>
                    {[
                        <li key={ing}>{ing}</li>
                        for ing in recipe.ingredients
                    ]}
                </ul>
            </section>

            <section style={{"marginBottom": "30px"}}>
                <h2>Instructions</h2>
                <p style={{"whiteSpace": "pre-wrap", "lineHeight": "1.6"}}>{recipe.instructions}</p>
            </section>

            {isMine and <section style={{"marginTop": "30px", "borderTop": "1px solid #ddd", "paddingTop": "20px"}}>
                <h2>Share Recipe</h2>
                <form onSubmit={share} style={{"display": "flex", "gap": "10px", "marginBottom": "20px"}}>
                    <input placeholder="Username" value={shareUsername}
                        onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}
                        style={{"flex": "1", "padding": "8px", "borderRadius": "4px", "border": "1px solid #ccc"}}/>
                    <button type="submit" style={{"padding": "8px 16px", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                        Share
                    </button>
                </form>
                {error and <p style={{"color": "#ff6b6b"}}>{error}</p>}
                {success and <p style={{"color": "#4CAF50"}}>{success}</p>}

                <div style={{"marginTop": "20px"}}>
                    <button onClick={lambda { deleteRecipe(); }}
                        style={{"padding": "10px 16px", "backgroundColor": "#ff6b6b", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                        Delete Recipe
                    </button>
                </div>
            </section>}
        </div> if recipe else <div>
            <p>Recipe not found.</p>
            <Link to="/">Back to recipes</Link>
        </div>}
    </div>
}
