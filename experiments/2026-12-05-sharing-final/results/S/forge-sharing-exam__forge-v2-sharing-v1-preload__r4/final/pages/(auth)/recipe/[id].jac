import from "@jac/runtime" { Link, useParams, useNavigate }
import from store {
    Recipe, get_recipe, update_recipe, delete_recipe,
    share_recipe, stop_sharing_recipe, get_sharing_list
}

def:pub RecipeDetail -> JsxPage {
    has recipe: Recipe | None = None;
    has title: str = "";
    has ingredients: str = "";
    has instructions: str = "";
    has isEditing: bool = False;
    has shareUsername: str = "";
    has sharedWith: list[str] = [];
    has error: str = "";
    has success: str = "";

    params = useParams();
    recipeId: str = params["id"];
    nav = useNavigate();

    can with [recipeId] entry { load(); }

    async def load {
        recipe = await get_recipe(recipeId);
        if recipe is not None {
            title = recipe.title;
            ingredients = recipe.ingredients;
            instructions = recipe.instructions;
            sharedWith = await get_sharing_list(recipeId);
        }
    }

    async def saveRecipe {
        if not title.strip() {
            error = "Title is required";
            return;
        }
        ok = await update_recipe(recipeId, title, ingredients, instructions);
        if ok {
            isEditing = False;
            error = "";
            success = "Recipe saved!";
            await load();
        } else {
            error = "Failed to save recipe";
        }
    }

    async def deleteRecipe {
        if confirm("Are you sure you want to delete this recipe?") {
            ok = await delete_recipe(recipeId);
            if ok {
                nav("/");
            } else {
                error = "Failed to delete recipe";
            }
        }
    }

    async def shareRecipe {
        if not shareUsername.strip() {
            error = "Username required";
            return;
        }
        ok = await share_recipe(recipeId, shareUsername);
        if ok {
            shareUsername = "";
            error = "";
            success = "Recipe shared!";
            await load();
        } else {
            error = "Failed to share. Check the username or already shared.";
        }
    }

    async def stopSharing(username: str) {
        ok = await stop_sharing_recipe(recipeId, username);
        if ok {
            success = "Sharing stopped!";
            await load();
        } else {
            error = "Failed to stop sharing";
        }
    }

    <div>
        <Link to="/" style={{ color: "#3498db", textDecoration: "none" }}>← Back to My Recipes</Link>

        {recipe is None and <p>Recipe not found</p>}

        {recipe is not None and <div style={{ backgroundColor: "white", padding: "2rem", borderRadius: "8px", boxShadow: "0 2px 8px rgba(0,0,0,0.1)", marginTop: "2rem" }}>
            <h1 style={{ marginTop: "0" }}>{recipe.title}</h1>

            {success and <p style={{ color: "#27ae60", backgroundColor: "#ecf0f1", padding: "1rem", borderRadius: "4px", marginBottom: "1rem" }}>{success}</p>}
            {error and <p style={{ color: "#e74c3c", backgroundColor: "#ecf0f1", padding: "1rem", borderRadius: "4px", marginBottom: "1rem" }}>{error}</p>}

            {isEditing and <div>
                <div style={{ marginBottom: "1rem" }}>
                    <label style={{ display: "block", marginBottom: "0.5rem", fontWeight: "bold" }}>Title</label>
                    <input
                        value={title}
                        onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                        style={{ width: "100%", padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box" }}
                    />
                </div>
                <div style={{ marginBottom: "1rem" }}>
                    <label style={{ display: "block", marginBottom: "0.5rem", fontWeight: "bold" }}>Ingredients</label>
                    <textarea
                        value={ingredients}
                        onChange={lambda (e: ChangeEvent) { ingredients = e.target.value; }}
                        style={{ width: "100%", padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box", minHeight: "150px", fontFamily: "monospace" }}
                    />
                </div>
                <div style={{ marginBottom: "1rem" }}>
                    <label style={{ display: "block", marginBottom: "0.5rem", fontWeight: "bold" }}>Instructions</label>
                    <textarea
                        value={instructions}
                        onChange={lambda (e: ChangeEvent) { instructions = e.target.value; }}
                        style={{ width: "100%", padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box", minHeight: "150px", fontFamily: "monospace" }}
                    />
                </div>
                <div style={{ display: "flex", gap: "1rem" }}>
                    <button
                        onClick={lambda { saveRecipe(); }}
                        style={{ padding: "0.75rem 1.5rem", backgroundColor: "#27ae60", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontWeight: "bold" }}
                    >
                        Save Recipe
                    </button>
                    <button
                        onClick={lambda { isEditing = False; }}
                        style={{ padding: "0.75rem 1.5rem", backgroundColor: "#95a5a6", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}
                    >
                        Cancel
                    </button>
                </div>
            </div>}

            {not isEditing and <div>
                <div style={{ marginBottom: "2rem" }}>
                    <h2>Ingredients</h2>
                    <pre style={{ backgroundColor: "#ecf0f1", padding: "1rem", borderRadius: "4px", whiteSpace: "pre-wrap", wordWrap: "break-word" }}>{ingredients or "No ingredients added"}</pre>
                </div>
                <div style={{ marginBottom: "2rem" }}>
                    <h2>Instructions</h2>
                    <pre style={{ backgroundColor: "#ecf0f1", padding: "1rem", borderRadius: "4px", whiteSpace: "pre-wrap", wordWrap: "break-word" }}>{instructions or "No instructions added"}</pre>
                </div>
                <div style={{ display: "flex", gap: "1rem", marginBottom: "2rem" }}>
                    <button
                        onClick={lambda { isEditing = True; error = ""; success = ""; }}
                        style={{ padding: "0.75rem 1.5rem", backgroundColor: "#3498db", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontWeight: "bold" }}
                    >
                        Edit Recipe
                    </button>
                    <button
                        onClick={lambda { deleteRecipe(); }}
                        style={{ padding: "0.75rem 1.5rem", backgroundColor: "#e74c3c", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}
                    >
                        Delete Recipe
                    </button>
                </div>
            </div>}

            <div style={{ borderTop: "2px solid #ecf0f1", paddingTop: "2rem" }}>
                <h2>Share Recipe</h2>
                <div style={{ display: "flex", gap: "0.5rem", marginBottom: "1rem" }}>
                    <input
                        placeholder="Username to share with"
                        value={shareUsername}
                        onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}
                        style={{ flex: "1", padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px" }}
                    />
                    <button
                        onClick={lambda { shareRecipe(); }}
                        style={{ padding: "0.75rem 1.5rem", backgroundColor: "#9b59b6", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontWeight: "bold" }}
                    >
                        Share
                    </button>
                </div>

                {len(sharedWith) > 0 and <div>
                    <h3>Shared with:</h3>
                    <ul style={{ margin: "0", paddingLeft: "1.5rem" }}>
                        {[
                            <li key={username} style={{ marginBottom: "0.5rem", display: "flex", justifyContent: "space-between", alignItems: "center" }}>
                                <span>{username}</span>
                                <button
                                    onClick={lambda { stopSharing(username); }}
                                    style={{ padding: "0.5rem 1rem", backgroundColor: "#e74c3c", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontSize: "0.9rem" }}
                                >
                                    Stop
                                </button>
                            </li>
                            for username in sharedWith
                        ]}
                    </ul>
                </div>}

                {len(sharedWith) == 0 and <p style={{ color: "#7f8c8d" }}>Not shared with anyone yet</p>}
            </div>
        </div>}
    </div>
}
