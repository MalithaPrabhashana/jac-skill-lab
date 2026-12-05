import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Recipe, get_recipe, remove_recipe, share_recipe, unshare_recipe }

def:pub RecipeDetail -> JsxPage {
    has recipe: Recipe | None = None,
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

    async def deleteRecipe {
        ok: bool = False;
        ok = await remove_recipe(recipeId);
        if ok { nav("/"); }
    }

    async def share {
        if not shareUsername.strip() {
            shareError = "Enter a username";
            return;
        }
        ok: bool = False;
        ok = await share_recipe(recipeId, shareUsername);
        if ok {
            shareSuccess = "Shared with " + shareUsername;
            shareError = "";
            shareUsername = "";
            await load();
        } else {
            shareError = "Failed to share (user not found or same user)";
            shareSuccess = "";
        }
    }

    async def unshare(username: str) {
        ok: bool = False;
        ok = await unshare_recipe(recipeId, username);
        if ok { await load(); }
    }

    <div>
        {loading and <p>Loading...</p>}
        {recipe is not None and <div>
            <Link to="/" style={{textDecoration: "none", color: "#007bff", marginBottom: "15px", display: "inline-block"}}>← Back</Link>

            <h1>{recipe.title}</h1>

            <div style={{display: "grid", gridTemplateColumns: "1fr 1fr", gap: "30px"}}>
                <div>
                    <h2>Ingredients</h2>
                    <pre style={{background: "#f5f5f5", padding: "15px", borderRadius: "4px", whiteSpace: "pre-wrap", wordWrap: "break-word"}}>{recipe.ingredients}</pre>
                </div>

                <div>
                    <h2>Instructions</h2>
                    <pre style={{background: "#f5f5f5", padding: "15px", borderRadius: "4px", whiteSpace: "pre-wrap", wordWrap: "break-word"}}>{recipe.instructions}</pre>
                </div>
            </div>

            <div style={{marginTop: "30px", borderTop: "1px solid #ddd", paddingTop: "20px"}}>
                <h2>Share Recipe</h2>
                <div style={{display: "flex", gap: "10px", marginBottom: "15px"}}>
                    <input placeholder="Enter username to share with" value={shareUsername}
                        onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}
                        style={{flex: "1", padding: "8px", border: "1px solid #ddd", borderRadius: "4px"}}/>
                    <button onClick={lambda { share(); }}
                        style={{padding: "8px 15px", background: "#17a2b8", color: "white", border: "none", borderRadius: "4px", cursor: "pointer"}}>
                        Share
                    </button>
                </div>
                {shareError and <p style={{color: "red"}}>{shareError}</p>}
                {shareSuccess and <p style={{color: "green"}}>{shareSuccess}</p>}

                {len(recipe.shared_with) > 0 and <div>
                    <h3>Shared With:</h3>
                    <ul style={{listStyle: "none", padding: "0"}}>
                        {[
                            <li key={u} style={{display: "flex", justifyContent: "space-between", alignItems: "center", padding: "8px", borderBottom: "1px solid #eee"}}>
                                <span>{u}</span>
                                <button onClick={lambda { unshare(u); }}
                                    style={{padding: "4px 10px", background: "#dc3545", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontSize: "0.9em"}}>
                                    Unshare
                                </button>
                            </li>
                            for u in recipe.shared_with
                        ]}
                    </ul>
                </div>}
            </div>

            <div style={{marginTop: "30px", paddingTop: "20px", borderTop: "1px solid #ddd"}}>
                <button onClick={lambda { deleteRecipe(); }}
                    style={{padding: "8px 15px", background: "#dc3545", color: "white", border: "none", borderRadius: "4px", cursor: "pointer"}}>
                    Delete Recipe
                </button>
            </div>
        </div>}

        {recipe is None and not loading and <div>
            <p>Recipe not found</p>
            <Link to="/">Back to recipes</Link>
        </div>}
    </div>
}
