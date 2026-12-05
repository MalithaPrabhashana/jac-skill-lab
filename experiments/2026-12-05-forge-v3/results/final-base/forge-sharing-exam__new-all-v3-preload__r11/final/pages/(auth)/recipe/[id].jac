import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Recipe, get_recipe, share_recipe, unshare_recipe, delete_recipe }

def:pub RecipePage -> JsxPage {
    has recipe: Recipe | None = None,
        shareUsername: str = "",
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

    async def addShare(e: FormEvent) {
        e.preventDefault();
        if not recipe or not shareUsername.strip() {
            error = "Please enter a username";
            return;
        }
        ok: bool = False;
        ok = await share_recipe(recipeId, shareUsername.strip());
        if not ok {
            error = "Failed to share or already shared";
            return;
        }
        success = "Recipe shared with " + shareUsername;
        shareUsername = "";
        error = "";
        await load();
    }

    async def removeShare(username: str) {
        if not recipe {
            return;
        }
        ok: bool = False;
        ok = await unshare_recipe(recipeId, username);
        if not ok {
            error = "Failed to unshare";
            return;
        }
        success = "Stopped sharing with " + username;
        error = "";
        await load();
    }

    async def deleteThis {
        ok: bool = False;
        ok = await delete_recipe(recipeId);
        if ok {
            nav("/");
            return;
        }
        error = "Failed to delete";
    }

    if recipe is None {
        return <div>
            <Link to="/">← Back</Link>
            {error and <p style={{ color: "red", marginTop: "1rem" }}>{error}</p>}
        </div>;
    }

    <div>
        <Link to="/" style={{ textDecoration: "none", color: "#2196F3" }}>← Back</Link>

        <div style={{ marginTop: "1.5rem", maxWidth: "800px" }}>
            <h1>{recipe.title}</h1>

            <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: "2rem", marginTop: "2rem" }}>
                <div>
                    <h2>Ingredients</h2>
                    <div style={{ background: "#f9f9f9", padding: "1rem", borderRadius: "8px", whiteSpace: "pre-wrap", fontFamily: "monospace" }}>
                        {recipe.ingredients}
                    </div>
                </div>

                <div>
                    <h2>Instructions</h2>
                    <div style={{ background: "#f9f9f9", padding: "1rem", borderRadius: "8px", whiteSpace: "pre-wrap", fontFamily: "monospace" }}>
                        {recipe.instructions}
                    </div>
                </div>
            </div>

            <div style={{ marginTop: "2rem", padding: "1rem", background: "#e3f2fd", borderRadius: "8px" }}>
                <h2>Share Recipe</h2>
                <form onSubmit={addShare} style={{ display: "flex", gap: "0.5rem", marginBottom: "1rem" }}>
                    <input
                        type="text"
                        value={shareUsername}
                        onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; error = ""; success = ""; }}
                        placeholder="Enter username to share with"
                        style={{ flex: 1, padding: "0.75rem", borderRadius: "4px", border: "1px solid #ddd", boxSizing: "border-box" }}
                    />
                    <button
                        type="submit"
                        style={{ padding: "0.75rem 1.5rem", background: "#4CAF50", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontWeight: "bold" }}>
                        Share
                    </button>
                </form>

                {error and <p style={{ color: "red" }}>{error}</p>}
                {success and <p style={{ color: "green" }}>{success}</p>}

                {len(recipe.shared_with) > 0 and <div>
                    <h3>Shared With:</h3>
                    <ul style={{ margin: "0.5rem 0", paddingLeft: "1.5rem" }}>
                        {[
                            <li key={username} style={{ marginBottom: "0.5rem", display: "flex", justifyContent: "space-between", alignItems: "center" }}>
                                <span>{username}</span>
                                <button
                                    onClick={lambda { removeShare(username); }}
                                    style={{ padding: "0.25rem 0.75rem", background: "#f44336", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontSize: "0.9rem" }}>
                                    Stop sharing
                                </button>
                            </li>
                            for username in recipe.shared_with
                        ]}
                    </ul>
                </div>}
                {len(recipe.shared_with) == 0 and <p style={{ color: "#666" }}>This recipe is not shared with anyone yet.</p>}
            </div>

            <div style={{ marginTop: "2rem" }}>
                <button
                    onClick={lambda { deleteThis(); }}
                    style={{ padding: "0.75rem 1.5rem", background: "#f44336", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontWeight: "bold" }}>
                    Delete Recipe
                </button>
            </div>
        </div>
    </div>
}
