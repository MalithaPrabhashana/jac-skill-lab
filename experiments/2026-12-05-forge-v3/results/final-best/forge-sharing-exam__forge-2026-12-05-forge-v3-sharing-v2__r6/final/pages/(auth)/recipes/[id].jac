import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Recipe, get_recipe, share_recipe, unshare_recipe }

def:pub RecipeDetailPage -> JsxPage {
    has recipe: Recipe | None = None,
        shareUsername: str = "",
        sharedWith: list[str] = [],
        message: str = "",
        error: str = "";

    params = useParams();
    recipeId: str = params["id"];
    nav = useNavigate();

    can with [recipeId] entry { load(); }

    async def load {
        recipe = await get_recipe(recipeId);
        if recipe is None { nav("/"); }
    }

    async def doShare(e: FormEvent) {
        e.preventDefault();
        if not shareUsername.strip() {
            error = "Username is required";
            return;
        }
        ok: bool = False;
        ok = await share_recipe(recipeId, shareUsername);
        if not ok {
            error = "Failed to share. User may not exist.";
            return;
        }
        error = "";
        message = "Recipe shared with " + shareUsername;
        shareUsername = "";
        await load();
    }

    async def doUnshare(username: str) {
        ok: bool = False;
        ok = await unshare_recipe(recipeId, username);
        if not ok {
            error = "Failed to unshare";
            return;
        }
        error = "";
        message = "Stopped sharing with " + username;
        await load();
    }

    <div style={{ maxWidth: "800px", margin: "0 auto" }}>
        <Link to="/" style={{ marginBottom: "20px", display: "inline-block", padding: "5px 10px", backgroundColor: "#666", color: "white", textDecoration: "none", borderRadius: "3px" }}>Back</Link>

        {recipe is None and <p>Loading...</p>}
        {recipe is not None and <div>
            <h2>{recipe.title}</h2>

            <div style={{ marginBottom: "30px" }}>
                <h3>Ingredients</h3>
                <ul>
                    {[<li key={ing}>{ing}</li> for ing in recipe.ingredients]}
                </ul>
            </div>

            <div style={{ marginBottom: "30px" }}>
                <h3>Instructions</h3>
                <p style={{ whiteSpace: "pre-wrap", backgroundColor: "#f5f5f5", padding: "15px", borderRadius: "5px" }}>
                    {recipe.instructions}
                </p>
            </div>

            <div style={{ marginBottom: "30px", border: "1px solid #ccc", padding: "20px", borderRadius: "5px" }}>
                <h3>Share Recipe</h3>
                <form onSubmit={doShare} style={{ display: "flex", gap: "10px", marginBottom: "15px" }}>
                    <input placeholder="Username to share with" value={shareUsername}
                        onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}
                        style={{ padding: "8px", fontSize: "16px", flex: "1" }}/>
                    <button type="submit" style={{ padding: "8px 15px", fontSize: "16px", cursor: "pointer" }}>
                        Share
                    </button>
                </form>
                {error and <p style={{ color: "red" }}>{error}</p>}
                {message and <p style={{ color: "green" }}>{message}</p>}

                <h4>Currently shared with:</h4>
                {len(sharedWith) == 0 and <p>Not shared with anyone yet.</p>}
                {len(sharedWith) > 0 and <ul>
                    {[
                        <li key={u} style={{ marginBottom: "10px", display: "flex", justifyContent: "space-between", alignItems: "center" }}>
                            <span>{u}</span>
                            <button onClick={lambda { doUnshare(u); }} style={{ padding: "5px 10px", backgroundColor: "#cc0000", color: "white", cursor: "pointer", border: "none", borderRadius: "3px" }}>
                                Unshare
                            </button>
                        </li>
                        for u in sharedWith
                    ]}
                </ul>}
            </div>
        </div>}
    </div>
}
