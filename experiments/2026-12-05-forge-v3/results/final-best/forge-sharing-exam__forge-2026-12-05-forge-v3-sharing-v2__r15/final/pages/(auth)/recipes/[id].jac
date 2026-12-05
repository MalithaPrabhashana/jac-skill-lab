import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Recipe, get_recipe, share_recipe, unshare_recipe }

def:pub RecipeDetailPage -> JsxPage {
    has recipe: Recipe | None = None,
        shareUsername: str = "",
        shareError: str = "",
        shareSuccess: str = "",
        isOwner: bool = True;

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
        ok: bool = False;
        ok = await share_recipe(recipeId, shareUsername);
        if not ok {
            shareError = "Could not share with this user. Check the username.";
            return;
        }
        shareError = "";
        shareSuccess = "Recipe shared successfully!";
        shareUsername = "";
    }

    async def doUnshare {
        ok: bool = False;
        ok = await unshare_recipe(recipeId, shareUsername);
        if not ok {
            shareError = "Could not stop sharing with this user.";
            return;
        }
        shareError = "";
        shareSuccess = "Stopped sharing.";
        shareUsername = "";
    }

    <div>
        <Link to="/" style={{ textDecoration: "none", color: "#0066cc", marginBottom: "20px", display: "inline-block" }}>
            ← Back to My Recipes
        </Link>

        {recipe and <div style={{ marginTop: "20px" }}>
            <h1>{recipe.title}</h1>

            <div style={{ marginBottom: "30px" }}>
                <h2>Ingredients</h2>
                <pre style={{ backgroundColor: "#f0f0f0", padding: "10px", borderRadius: "4px", whiteSpace: "pre-wrap", wordWrap: "break-word" }}>
                    {recipe.ingredients}
                </pre>
            </div>

            <div style={{ marginBottom: "30px" }}>
                <h2>Instructions</h2>
                <p style={{ whiteSpace: "pre-wrap", lineHeight: "1.6" }}>
                    {recipe.instructions}
                </p>
            </div>

            <div style={{ border: "1px solid #ddd", padding: "15px", borderRadius: "8px", backgroundColor: "#f9f9f9" }}>
                <h2>Share Recipe</h2>
                <form onSubmit={doShare} style={{ marginBottom: "10px" }}>
                    <input
                        placeholder="Enter username to share with"
                        value={shareUsername}
                        onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}
                        style={{ width: "100%", padding: "8px", marginBottom: "10px", boxSizing: "border-box" }}
                    />
                    <div style={{ display: "flex", gap: "10px" }}>
                        <button
                            type="submit"
                            style={{ padding: "10px 15px", cursor: "pointer", backgroundColor: "#0066cc", color: "white", border: "none", borderRadius: "4px" }}
                        >
                            Share
                        </button>
                        <button
                            type="button"
                            onClick={lambda { doUnshare(); }}
                            style={{ padding: "10px 15px", cursor: "pointer", backgroundColor: "#cc6600", color: "white", border: "none", borderRadius: "4px" }}
                        >
                            Stop Sharing
                        </button>
                    </div>
                </form>
                {shareError and <p style={{ color: "#cc0000" }}>{shareError}</p>}
                {shareSuccess and <p style={{ color: "#00aa00" }}>{shareSuccess}</p>}
            </div>
        </div>}

        {not recipe and <p>Recipe not found.</p>}
    </div>
}
