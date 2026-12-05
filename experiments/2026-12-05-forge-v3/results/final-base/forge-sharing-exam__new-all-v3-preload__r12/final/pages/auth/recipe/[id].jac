import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Recipe, get_recipe, update_recipe, share_recipe, unshare_recipe, search_usernames }

def:pub RecipeDetailPage -> JsxPage {
    has recipe: Recipe | None = None,
        username: str = "",
        isEditing: bool = False,
        editTitle: str = "",
        editIngredients: str = "",
        editInstructions: str = "",
        shareQuery: str = "",
        shareResults: list[str] = [],
        error: str = "",
        showShareForm: bool = False;

    params = useParams();
    recipeId: str = params["id"];
    nav = useNavigate();

    async can with [recipeId] entry { await load(); }

    async def load {
        if not username {
            username = "user";
        }
        recipe = await get_recipe(recipeId, username);
        if recipe is not None {
            editTitle = recipe.title;
            editIngredients = "\n".join(recipe.ingredients);
            editInstructions = recipe.instructions;
            isEditing = False;
        }
    }

    async def saveChanges {
        if not editTitle.strip() {
            error = "Title is required";
            return;
        }
        ingredients = [i.strip() for i in editIngredients.split("\n") if i.strip()];
        ok: bool = False;
        ok = await update_recipe(recipeId, editTitle, ingredients, editInstructions, username);
        if ok {
            error = "";
            isEditing = False;
            await load();
        } else {
            error = "Failed to update recipe";
        }
    }

    async def searchUsers(query: str) {
        if not query.strip() {
            shareResults = [];
            return;
        }
        results: list[str] = [];
        results = await search_usernames(query);
        shareResults = [u for u in results if u != username];
    }

    async def doShareRecipe(target: str) {
        ok: bool = False;
        ok = await share_recipe(recipeId, target, username);
        if ok {
            shareQuery = "";
            shareResults = [];
            showShareForm = False;
            await load();
        }
    }

    async def doUnshareRecipe(target: str) {
        ok: bool = False;
        ok = await unshare_recipe(recipeId, target, username);
        if ok {
            await load();
        }
    }

    <>{
        recipe is None and <div style={{ padding: "2rem", textAlign: "center", color: "#999" }}>
            <p>Recipe not found or you don't have access to it.</p>
            <Link to="/" style={{ color: "#4c6ef5", textDecoration: "none" }}>Back to recipes</Link>
        </div>
    }

    {
        recipe is not None and <div style={{ padding: "2rem", maxWidth: "900px", margin: "0 auto" }}>
        <Link to="/" style={{ color: "#4c6ef5", textDecoration: "none", marginBottom: "1rem", display: "inline-block" }}>← Back to recipes</Link>

        {isEditing == False and <div style={{ backgroundColor: "white", padding: "2rem", borderRadius: "8px", boxShadow: "0 2px 8px rgba(0,0,0,0.1)", marginBottom: "2rem" }}>
            <div style={{ display: "flex", justifyContent: "space-between", alignItems: "start", marginBottom: "1rem" }}>
                <h1 style={{ marginTop: 0 }}>{recipe.title}</h1>
                {recipe.owner == username and <button
                    onClick={lambda { isEditing = True; }}
                    style={{ backgroundColor: "#4c6ef5", color: "white", border: "none", padding: "0.5rem 1rem", cursor: "pointer", borderRadius: "4px" }}
                >Edit</button>}
            </div>

            <p style={{ color: "#666" }}>by {recipe.owner}</p>

            <h3>Ingredients</h3>
            <ul>
                {[<li key={i}>{recipe.ingredients[i]}</li> for i in range(len(recipe.ingredients))]}
            </ul>

            <h3>Instructions</h3>
            <p style={{ whiteSpace: "pre-wrap", lineHeight: 1.6 }}>{recipe.instructions}</p>

            {recipe.owner == username and <div style={{ marginTop: "2rem", paddingTop: "2rem", borderTop: "1px solid #ddd" }}>
                <h3>Sharing</h3>
                {len(recipe.shared_with) == 0 and <p style={{ color: "#999" }}>Not shared with anyone</p>}
                {len(recipe.shared_with) > 0 and <div style={{ marginBottom: "1rem" }}>
                    <p><strong>Shared with:</strong></p>
                    <div style={{ display: "flex", flexWrap: "wrap", gap: "0.5rem" }}>
                        {[
                            <div key={u} style={{ backgroundColor: "#e7f5ff", padding: "0.5rem 1rem", borderRadius: "20px", display: "flex", justifyContent: "space-between", alignItems: "center", gap: "0.5rem" }}>
                                <span>{u}</span>
                                <button
                                    onClick={lambda { doUnshareRecipe(u); }}
                                    style={{ backgroundColor: "transparent", color: "#ff6b6b", border: "none", cursor: "pointer", fontSize: "1.2rem", padding: "0" }}
                                >×</button>
                            </div>
                            for u in recipe.shared_with
                        ]}
                    </div>
                </div>}

                <button
                    onClick={lambda { showShareForm = not showShareForm; shareQuery = ""; shareResults = []; }}
                    style={{ backgroundColor: "#51cf66", color: "white", border: "none", padding: "0.5rem 1rem", cursor: "pointer", borderRadius: "4px" }}
                >{"Cancel" if showShareForm else "Share Recipe"}</button>

                {showShareForm and <div style={{ marginTop: "1rem", padding: "1rem", backgroundColor: "#f9f9f9", borderRadius: "4px" }}>
                    <input
                        type="text"
                        placeholder="Search username..."
                        value={shareQuery}
                        onChange={lambda (e: ChangeEvent) { shareQuery = e.target.value; }}
                        onKeyUp={lambda { searchUsers(shareQuery); }}
                        style={{ width: "100%", padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box", marginBottom: "0.5rem" }}
                    />
                    {len(shareResults) > 0 and <div style={{ border: "1px solid #ddd", borderRadius: "4px", maxHeight: "200px", overflowY: "auto" }}>
                        {[
                            <div
                                key={u}
                                onClick={lambda { doShareRecipe(u); }}
                                style={{ padding: "0.75rem", borderBottom: "1px solid #eee", cursor: "pointer", hover: { backgroundColor: "#f0f0f0" } }}
                            >{u}</div>
                            for u in shareResults
                        ]}
                    </div>}
                </div>}
            </div>}
        </div>}

        {isEditing and <div style={{ backgroundColor: "white", padding: "2rem", borderRadius: "8px", boxShadow: "0 2px 8px rgba(0,0,0,0.1)" }}>
            <h2>Edit Recipe</h2>

            <div style={{ marginBottom: "1rem" }}>
                <label style={{ display: "block", marginBottom: "0.5rem", fontWeight: "bold" }}>Title</label>
                <input
                    type="text"
                    value={editTitle}
                    onChange={lambda (e: ChangeEvent) { editTitle = e.target.value; error = ""; }}
                    style={{ width: "100%", padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box", fontSize: "1rem" }}
                />
            </div>

            <div style={{ marginBottom: "1rem" }}>
                <label style={{ display: "block", marginBottom: "0.5rem", fontWeight: "bold" }}>Ingredients (one per line)</label>
                <textarea
                    value={editIngredients}
                    onChange={lambda (e: ChangeEvent) { editIngredients = e.target.value; }}
                    style={{ width: "100%", padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box", fontSize: "1rem", minHeight: "120px", fontFamily: "monospace" }}
                />
            </div>

            <div style={{ marginBottom: "1rem" }}>
                <label style={{ display: "block", marginBottom: "0.5rem", fontWeight: "bold" }}>Instructions</label>
                <textarea
                    value={editInstructions}
                    onChange={lambda (e: ChangeEvent) { editInstructions = e.target.value; }}
                    style={{ width: "100%", padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box", fontSize: "1rem", minHeight: "150px" }}
                />
            </div>

            {error and <div style={{ color: "#ff6b6b", marginBottom: "1rem", padding: "0.75rem", backgroundColor: "#ffe0e0", borderRadius: "4px" }}>{error}</div>}

            <div style={{ display: "flex", gap: "1rem" }}>
                <button
                    onClick={lambda { saveChanges(); }}
                    style={{ backgroundColor: "#51cf66", color: "white", border: "none", padding: "0.75rem 1.5rem", cursor: "pointer", borderRadius: "4px", fontWeight: "bold" }}
                >Save</button>
                <button
                    onClick={lambda { isEditing = False; load(); }}
                    style={{ backgroundColor: "#999", color: "white", border: "none", padding: "0.75rem 1.5rem", cursor: "pointer", borderRadius: "4px" }}
                >Cancel</button>
            </div>
        </div>}
    </div>
    }
    </>
}
