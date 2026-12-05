import from "@jac/runtime" { Link, useParams }
import from store { Recipe, get_recipe, share_recipe }

def:pub RecipePage -> JsxPage {
    has recipe: Recipe | None = None,
        share_with_username: str = "",
        error: str = "",
        success: str = "",
        loading: bool = True,
        username: str = "";

    params = useParams();
    recipe_id: str = params["id"];

    can with [recipe_id] entry {
        username = "";
        load();
    }

    async def load {
        loading = True;
        error = "";
        success = "";

        recipe = await get_recipe(recipe_id);

        loading = False;
    }

    async def shareRecipe(e: FormEvent) {
        e.preventDefault();

        if not share_with_username.strip() {
            error = "Enter a username";
            return;
        }

        if share_with_username == username {
            error = "Can't share with yourself";
            return;
        }

        ok: bool = False;
        ok = await share_recipe(username, recipe_id, share_with_username);

        if ok {
            success = "Recipe shared with " + share_with_username;
            share_with_username = "";
        } else {
            error = "Failed to share recipe (or already shared)";
        }
    }

    <div>
        {loading and <div style={{"textAlign": "center", "padding": "2rem"}}>Loading...</div>}

        {not loading and recipe is None and <div style={{"maxWidth": "1200px", "margin": "0 auto", "padding": "2rem"}}>
            <p style={{"color": "#ff6b6b"}}>Recipe not found</p>
            <Link to="/">Back to recipes</Link>
        </div>}

        {not loading and recipe is not None and <div style={{"maxWidth": "1200px", "margin": "0 auto", "padding": "2rem"}}>
            <Link to="/" style={{"marginBottom": "1rem", "display": "block", "color": "#2196F3"}}>Back to recipes</Link>

            <div style={{"backgroundColor": "white", "padding": "2rem", "borderRadius": "8px", "boxShadow": "0 2px 4px rgba(0,0,0,0.1)", "marginBottom": "2rem"}}>
                <h1 style={{"marginTop": "0"}}>{recipe.title}</h1>

                <div style={{"display": "grid", "gridTemplateColumns": "1fr 1fr", "gap": "2rem"}}>
                    <div>
                        <h2>Ingredients</h2>
                        <p style={{"whiteSpace": "pre-wrap"}}>{recipe.ingredients}</p>
                    </div>

                    <div>
                        <h2>Instructions</h2>
                        <p style={{"whiteSpace": "pre-wrap"}}>{recipe.instructions}</p>
                    </div>
                </div>
            </div>

            <div style={{"backgroundColor": "white", "padding": "2rem", "borderRadius": "8px", "boxShadow": "0 2px 4px rgba(0,0,0,0.1)"}}>
                <h2>Share Recipe</h2>

                <form onSubmit={shareRecipe} style={{"marginBottom": "1.5rem"}}>
                    <div style={{"display": "flex", "gap": "0.5rem"}}>
                        <input placeholder="Username to share with" value={share_with_username}
                            onChange={lambda (e: ChangeEvent) { share_with_username = e.target.value; }}
                            style={{"flex": "1", "padding": "0.5rem", "border": "1px solid #ddd", "borderRadius": "4px"}}/>
                        <button type="submit" style={{"padding": "0.5rem 1rem", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Share</button>
                    </div>
                </form>

                {error and <p style={{"color": "#ff6b6b"}}>{error}</p>}
                {success and <p style={{"color": "#4CAF50"}}>{success}</p>}
            </div>
        </div>}
    </div>
}
