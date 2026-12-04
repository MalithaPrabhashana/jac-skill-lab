import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Recipe, get_recipes, share_recipe, unshare_recipe, delete_recipe }

def:pub RecipeDetail -> JsxPage {
    has recipe: Recipe | None = None,
        shareUsername: str = "",
        shareError: str = "",
        shareSuccess: str = "",
        allRecipes: list[Recipe] = [];

    params = useParams();
    recipeId: str = params["id"];
    nav = useNavigate();

    async def loadRecipe {
        allRecipes = await get_recipes();
        for r in allRecipes {
            if jid(r) == recipeId {
                recipe = r;
                return;
            }
        }
    }

    async def addShare {
        if not shareUsername.strip() {
            shareError = "Enter a username";
            return;
        }
        shareError = "";
        shareSuccess = "";
        ok: bool = False;
        ok = await share_recipe(recipeId, shareUsername.strip());
        if not ok {
            shareError = "Failed to share recipe";
            return;
        }
        shareSuccess = "Recipe shared with " + shareUsername;
        shareUsername = "";
        await loadRecipe();
    }

    async def removeShare(username: str) {
        ok: bool = False;
        ok = await unshare_recipe(recipeId, username);
        if ok {
            await loadRecipe();
        }
    }

    async def deleteRecipe {
        ok: bool = False;
        ok = await delete_recipe(recipeId);
        if ok {
            nav("/");
        }
    }

    can with [recipeId] entry {
        stored: str | None = None;
        stored = localStorage.getItem("currentUser");
        if not stored or stored == "" {
            nav("/login");
            return;
        }
        loadRecipe();
    }

    <div>
        {recipe and <><div style={{"marginBottom": "2rem"}}>
            <Link to="/" style={{"color": "#3498db", "textDecoration": "none", "fontWeight": "bold"}}>← Back to recipes</Link>
        </div>

        <div style={{"background": "white", "padding": "2rem", "borderRadius": "8px", "boxShadow": "0 2px 4px rgba(0,0,0,0.1)", "marginBottom": "2rem"}}>
            <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start", "marginBottom": "1.5rem"}}>
                <h1 style={{"margin": "0", "color": "#2c3e50"}}>{recipe.title}</h1>
                <button onClick={lambda {
                    if confirm("Delete this recipe? This cannot be undone.") {
                        deleteRecipe();
                    }
                }} style={{"padding": "0.5rem 1rem", "background": "#e74c3c", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                    🗑️ Delete
                </button>
            </div>

            <div style={{"display": "grid", "gridTemplateColumns": "1fr 1fr", "gap": "2rem", "marginBottom": "2rem"}}>
                <div>
                    <h2 style={{"color": "#2c3e50", "marginTop": "0"}}>Ingredients</h2>
                    <div style={{"background": "#f8f9fa", "padding": "1rem", "borderRadius": "4px", "whiteSpace": "pre-wrap", "fontFamily": "monospace", "lineHeight": "1.6"}}>
                        {recipe.ingredients}
                    </div>
                </div>

                <div>
                    <h2 style={{"color": "#2c3e50", "marginTop": "0"}}>Instructions</h2>
                    <div style={{"background": "#f8f9fa", "padding": "1rem", "borderRadius": "4px", "whiteSpace": "pre-wrap", "lineHeight": "1.6"}}>
                        {recipe.instructions}
                    </div>
                </div>
            </div>

            <div style={{"borderTop": "1px solid #ddd", "paddingTop": "2rem"}}>
                <h2 style={{"color": "#2c3e50", "marginTop": "0"}}>Share Recipe</h2>

                <div style={{"background": "#ecf0f1", "padding": "1rem", "borderRadius": "4px", "marginBottom": "1rem"}}>
                    <p style={{"margin": "0", "color": "#2c3e50", "fontWeight": "bold"}}>Share this recipe with another user</p>
                    <p style={{"margin": "0.5rem 0 0 0", "color": "#7f8c8d", "fontSize": "0.9rem"}}>They'll be able to view it, but not edit or delete it.</p>
                </div>

                <div style={{"display": "flex", "gap": "0.5rem", "marginBottom": "1rem"}}>
                    <input placeholder="Enter username" value={shareUsername}
                        onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}
                        onKeyPress={lambda (e: KeyboardEvent) {
                            if e.key == "Enter" { addShare(); }
                        }}
                        style={{"flex": "1", "padding": "0.75rem", "border": "1px solid #ddd", "borderRadius": "4px", "fontSize": "1rem"}}/>
                    <button onClick={lambda { addShare(); }} style={{"padding": "0.75rem 1.5rem", "background": "#3498db", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                        Share
                    </button>
                </div>

                {shareError and <p style={{"color": "#e74c3c", "margin": "0.5rem 0"}}>{shareError}</p>}
                {shareSuccess and <p style={{"color": "#27ae60", "margin": "0.5rem 0"}}>{shareSuccess}</p>}

                {recipe.sharedWith and len(recipe.sharedWith) > 0 and <div style={{"marginTop": "1.5rem"}}>
                    <h3 style={{"color": "#2c3e50", "marginTop": "0"}}>Shared with:</h3>
                    <div style={{"display": "flex", "flexWrap": "wrap", "gap": "0.5rem"}}>
                        {[
                            <div key={username} style={{"display": "flex", "alignItems": "center", "gap": "0.5rem", "background": "#3498db", "color": "white", "padding": "0.5rem 1rem", "borderRadius": "20px", "fontSize": "0.9rem"}}>
                                <span>{username}</span>
                                <button onClick={lambda { removeShare(username); }} style={{"background": "none", "border": "none", "color": "white", "cursor": "pointer", "fontSize": "1rem", "padding": "0", "lineHeight": "1"}}>
                                    ×
                                </button>
                            </div>
                            for username in recipe.sharedWith
                        ]}
                    </div>
                </div>}
            </div>
        </div></> }

        {not recipe and <div style={{"textAlign": "center", "padding": "3rem 1rem", "color": "#7f8c8d"}}>
            <p>Recipe not found</p>
            <Link to="/" style={{"color": "#3498db", "textDecoration": "none", "fontWeight": "bold"}}>← Back to recipes</Link>
        </div>}
    </div>
}
