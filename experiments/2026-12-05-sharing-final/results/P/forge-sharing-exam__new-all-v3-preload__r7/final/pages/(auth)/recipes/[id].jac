import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Recipe, get_recipe, share_recipe, unshare_recipe }

def:pub RecipePage -> JsxPage {
    has recipe: Recipe | None = None,
        username: str = "",
        newRecipient: str = "",
        error: str = "",
        success: str = "";

    params = useParams();
    recipeId: str = params["id"];
    nav = useNavigate();

    can with [recipeId] entry { load(); }

    async def load {
        if not username {
            u: str = localStorage.getItem("recipebox_username") or "";
            if u {
                username = u;
            }
        }
        if username {
            recipe = await get_recipe(recipeId, username);
            if recipe is None {
                nav("/");
            }
        }
    }

    async def share(e: FormEvent) {
        e.preventDefault();
        if not newRecipient.strip() {
            error = "Enter a username";
            return;
        }
        ok: bool = await share_recipe(recipeId, username, newRecipient.strip());
        if ok {
            newRecipient = "";
            error = "";
            success = "Shared with " + newRecipient;
            await load();
        } else {
            error = "Failed to share or already shared";
        }
    }

    async def unshare(recipient: str) {
        ok: bool = await unshare_recipe(recipeId, username, recipient);
        if ok {
            await load();
        }
    }

    <div>
        {recipe is None and <div style={{ padding: "2rem", textAlign: "center", color: "#666" }}>
            Loading or recipe not found...
        </div> or <div style={{ padding: "2rem", maxWidth: "800px", margin: "0 auto" }}>
            <Link to="/" style={{ color: "#2196F3", textDecoration: "none", marginBottom: "1rem", display: "inline-block" }}>
                ← Back to Recipes
            </Link>

            <div style={{ backgroundColor: "white", padding: "2rem", borderRadius: "8px", boxShadow: "0 2px 10px rgba(0,0,0,0.1)", marginBottom: "2rem" }}>
                {recipe is not None and <div>
                    <h1 style={{ marginTop: 0 }}>{recipe.title}</h1>

                    <section style={{ marginBottom: "2rem" }}>
                        <h2 style={{ fontSize: "1.3rem", borderBottom: "2px solid #4CAF50", paddingBottom: "0.5rem" }}>Ingredients</h2>
                        <p style={{ whiteSpace: "pre-wrap", fontFamily: "monospace", lineHeight: 1.6 }}>
                            {recipe.ingredients}
                        </p>
                    </section>

                    <section style={{ marginBottom: "2rem" }}>
                        <h2 style={{ fontSize: "1.3rem", borderBottom: "2px solid #4CAF50", paddingBottom: "0.5rem" }}>Instructions</h2>
                        <p style={{ whiteSpace: "pre-wrap", lineHeight: 1.8 }}>
                            {recipe.instructions}
                        </p>
                    </section>

                    {recipe.owner == username and <section style={{ backgroundColor: "#f5f5f5", padding: "1.5rem", borderRadius: "8px" }}>
                        <h2 style={{ fontSize: "1.1rem", marginTop: 0 }}>Share This Recipe</h2>

                        <form onSubmit={share} style={{ display: "flex", gap: "0.5rem", marginBottom: "1rem" }}>
                            <input type="text" placeholder="Username to share with"
                                value={newRecipient}
                                onChange={lambda (e: ChangeEvent) { newRecipient = e.target.value; }}
                                style={{ flex: 1, padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", fontSize: "1rem" }}/>
                            <button type="submit"
                                style={{ padding: "0.75rem 1.5rem", backgroundColor: "#4CAF50", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontWeight: "bold" }}>
                                Share
                            </button>
                        </form>

                        {error and <p style={{ color: "red", marginBottom: "1rem" }}>{error}</p>}
                        {success and <p style={{ color: "green", marginBottom: "1rem" }}>{success}</p>}

                        {len(recipe.shared_with) > 0 and <div>
                            <h3>Shared With:</h3>
                            <ul style={{ margin: "0.5rem 0", paddingLeft: "1.5rem" }}>
                                {[
                                    <li key={recipient} style={{ marginBottom: "0.5rem", display: "flex", justifyContent: "space-between", alignItems: "center" }}>
                                        <span>{recipient}</span>
                                        <button onClick={lambda { unshare(recipient); }}
                                            style={{ padding: "0.25rem 0.75rem", backgroundColor: "#f44336", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontSize: "0.85rem" }}>
                                            Remove
                                        </button>
                                    </li>
                                    for recipient in recipe.shared_with
                                ]}
                            </ul>
                        </div> or <p style={{ color: "#666", fontStyle: "italic" }}>Not shared with anyone yet</p>}
                    </section>}

                    {recipe.owner != username and len(recipe.shared_with) > 0 and <p style={{ color: "#666", fontStyle: "italic" }}>
                        Shared by {recipe.owner}
                    </p>}
                </div>}
            </div>
        </div>}
    </div>
}
