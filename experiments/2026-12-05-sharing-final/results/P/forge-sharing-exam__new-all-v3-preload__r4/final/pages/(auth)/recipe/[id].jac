import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Recipe, get_recipe, share_recipe, unshare_recipe, delete_recipe }

def:pub RecipePage -> JsxPage {
    has recipe: Recipe | None = None,
        username: str = "user",
        shareUsername: str = "",
        shareError: str = "",
        shareSuccess: str = "",
        loading: bool = True;

    params = useParams();
    recipeId: str = params["id"];
    nav = useNavigate();

    can with [recipeId] entry { load(); }

    async def load {
        loading = True;
        recipe = await get_recipe(recipeId);
        loading = False;
    }

    async def doShare {
        if not shareUsername.strip() {
            shareError = "Enter a username";
            return;
        }
        shareError = "";
        shareSuccess = "";
        
        ok: bool = False;
        ok = await share_recipe(recipeId, shareUsername.strip(), username);
        if not ok {
            shareError = "Failed to share recipe";
            return;
        }
        
        shareSuccess = "Shared with " + shareUsername;
        shareUsername = "";
        await load();
    }

    async def doUnshare(uname: str) {
        ok: bool = False;
        ok = await unshare_recipe(recipeId, uname, username);
        if not ok {
            return;
        }
        await load();
    }

    async def doDelete {
        ok: bool = False;
        ok = await delete_recipe(recipeId, username);
        if not ok {
            return;
        }
        nav("/");
    }

    if loading {
        return <p>Loading recipe...</p>;
    }
    if recipe is None {
        return <div>
            <p>Recipe not found.</p>
            <Link to="/">Back to recipes</Link>
        </div>;
    }
    return <div style={{"fontFamily": "sans-serif", "maxWidth": "700px", "margin": "20px auto"}}>
        <Link to="/">← Back</Link>
        
        <h1>{recipe.title}</h1>
        
        <div style={{"marginBottom": "20px", "padding": "10px", "backgroundColor": "#f9f9f9", "borderRadius": "4px"}}>
            <p style={{"color": "#666", "fontSize": "0.9em"}}>By {recipe.owner}</p>
        </div>

        <div style={{"marginBottom": "30px"}}>
            <h2>Ingredients</h2>
            <ul>
                {[<li key={ing}>{ing}</li> for ing in recipe.ingredients]}
            </ul>
        </div>

        <div style={{"marginBottom": "30px"}}>
            <h2>Instructions</h2>
            <p style={{"whiteSpace": "pre-wrap", "lineHeight": "1.6"}}>{recipe.instructions}</p>
        </div>

        {recipe.owner == username and <div style={{"marginTop": "30px", "borderTop": "2px solid #ccc", "paddingTop": "20px"}}>
            <h2>Sharing</h2>
            
            {len(recipe.shared_with) > 0 and <div style={{"marginBottom": "20px"}}>
                <h3>Shared with:</h3>
                <ul style={{"listStyle": "none", "padding": "0"}}>
                    {[
                        <li key={u} style={{"marginBottom": "8px", "display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                            <span>{u}</span>
                            <button onClick={lambda { doUnshare(u); }}
                                style={{"padding": "5px 10px", "backgroundColor": "#dc3545", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "0.9em"}}>
                                Stop sharing
                            </button>
                        </li>
                        for u in recipe.shared_with
                    ]}
                </ul>
            </div>}
            
            <div style={{"display": "flex", "gap": "10px", "marginBottom": "20px"}}>
                <input type="text" placeholder="Username to share with" value={shareUsername}
                    onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}
                    style={{"flex": "1", "padding": "8px", "borderRadius": "4px", "border": "1px solid #ccc"}}/>
                <button onClick={lambda { doShare(); }}
                    style={{"padding": "8px 15px", "backgroundColor": "#28a745", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                    Share
                </button>
            </div>
            
            {shareError and <p style={{"color": "red"}}>{shareError}</p>}
            {shareSuccess and <p style={{"color": "green"}}>{shareSuccess}</p>}
            
            <div style={{"marginTop": "20px"}}>
                <button onClick={lambda { doDelete(); }}
                    style={{"padding": "8px 15px", "backgroundColor": "#dc3545", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                    Delete Recipe
                </button>
            </div>
        </div>}
    </div>;
}
