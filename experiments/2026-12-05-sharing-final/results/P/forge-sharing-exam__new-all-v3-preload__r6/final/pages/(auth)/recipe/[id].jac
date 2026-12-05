import from "@jac/runtime" { Link, useParams }
import from store { Recipe, get_recipe, share_recipe, unshare_recipe }

def:pub RecipePage -> JsxPage {
    has recipe: Recipe | None = None;
    has username: str = "";
    has shareUsername: str = "";
    has error: str = "";
    has success: str = "";
    has isOwner: bool = False;

    params = useParams();
    recipeId: str = params["id"];

    can with [recipeId] entry {
        load();
    }

    async def load {
        username = localStorage.getItem("username") or "";
        recipe = await get_recipe(recipeId);
        isOwner = recipe is not None and recipe.owner == username;
    }

    async def share(e: FormEvent) {
        e.preventDefault();
        if not shareUsername.strip() {
            error = "Username required";
            return;
        }
        if shareUsername.strip() == username {
            error = "Cannot share with yourself";
            return;
        }
        if recipe is None {
            error = "Recipe not found";
            return;
        }
        ok: bool = False;
        ok = await share_recipe(recipeId, username, shareUsername.strip());
        if ok {
            error = "";
            success = "Shared with " + shareUsername + "!";
            shareUsername = "";
            await load();
            setTimeout(lambda { success = ""; }, 3000);
        } else {
            error = "Failed to share";
        }
    }

    async def unshare(sharedUsername: str) {
        if recipe is None {
            error = "Recipe not found";
            return;
        }
        ok: bool = False;
        ok = await unshare_recipe(recipeId, username, sharedUsername);
        if ok {
            await load();
        }
    }

    <>
        {recipe is None and <div style={{"padding": "2rem", "textAlign": "center"}}>
            <p>Recipe not found</p>
            <Link to="/">Back to recipes</Link>
        </div>}

        {recipe is not None and <div>
            <div style={{"marginBottom": "2rem"}}>
                <Link to="/" style={{"color": "#333", "textDecoration": "none", "marginBottom": "1rem", "display": "inline-block"}}>← Back</Link>
                <h1 style={{"margin": "0.5rem 0 0 0"}}>{recipe.title}</h1>
                {not isOwner and <p style={{"margin": "0.5rem 0 0 0", "color": "#666"}}>By {recipe.owner}</p>}
            </div>

            <div style={{"display": "grid", "gridTemplateColumns": "1fr 1fr", "gap": "2rem"}}>
                <div>
                    <h2>Ingredients</h2>
                    <div style={{"whiteSpace": "pre-wrap", "lineHeight": "1.6", "padding": "1rem", "backgroundColor": "#f9f9f9", "borderRadius": "4px"}}>
                        {recipe.ingredients}
                    </div>
                </div>
                <div>
                    <h2>Instructions</h2>
                    <div style={{"whiteSpace": "pre-wrap", "lineHeight": "1.6", "padding": "1rem", "backgroundColor": "#f9f9f9", "borderRadius": "4px"}}>
                        {recipe.instructions}
                    </div>
                </div>
            </div>

            {isOwner and <div style={{"marginTop": "3rem", "padding": "2rem", "backgroundColor": "#f0f0f0", "borderRadius": "8px"}}>
                <h2>Share Recipe</h2>
                <form onSubmit={share} style={{"display": "flex", "gap": "1rem", "marginBottom": "1.5rem"}}>
                    <input 
                        placeholder="Username to share with" 
                        value={shareUsername}
                        onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}
                        style={{"flex": "1", "padding": "0.75rem", "border": "1px solid #ddd", "borderRadius": "4px", "fontSize": "1rem"}}
                    />
                    <button 
                        type="submit"
                        style={{"padding": "0.75rem 1.5rem", "backgroundColor": "#4caf50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}
                    >
                        Share
                    </button>
                </form>
                {error and <p style={{"color": "#ff6b6b", "margin": "0 0 1rem 0"}}>{error}</p>}
                {success and <p style={{"color": "#4caf50", "margin": "0 0 1rem 0"}}>{success}</p>}

                {len(recipe.sharedWith) > 0 and <div>
                    <h3>Shared with:</h3>
                    <div style={{"display": "flex", "flexDirection": "column", "gap": "0.5rem"}}>
                        {[
                            <div key={sharedUser} style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center", "padding": "0.75rem", "backgroundColor": "white", "borderRadius": "4px", "border": "1px solid #ddd"}}>
                                <span>{sharedUser}</span>
                                <button 
                                    onClick={lambda { unshare(sharedUser); }}
                                    style={{"padding": "0.5rem 1rem", "backgroundColor": "#ff6b6b", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}
                                >
                                    Unshare
                                </button>
                            </div>
                            for sharedUser in recipe.sharedWith
                        ]}
                    </div>
                </div>}
            </div>}
        </div>}
    </>
}
