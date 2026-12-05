import from "@jac/runtime" { Link, useNavigate }
import from store { Recipe, list_recipes, delete_recipe, add_recipe }

def:pub RecipeListPage -> JsxPage {
    has recipes: list[Recipe] = [],
        username: str = "",
        newTitle: str = "",
        newIngredients: str = "",
        newInstructions: str = "",
        error: str = "",
        showForm: bool = False;

    async can with entry {
        await load();
    }

    async def load {
        if not username {
            username = "user";
        }
        recipes = await list_recipes(username);
    }

    async def addRecipe {
        if not newTitle.strip() {
            error = "Title is required";
            return;
        }
        ingredients = [i.strip() for i in newIngredients.split("\n") if i.strip()];
        recipe: Recipe | None = None;
        recipe = await add_recipe(newTitle, ingredients, newInstructions, username);
        if recipe is None {
            error = "Failed to add recipe";
            return;
        }
        newTitle = "";
        newIngredients = "";
        newInstructions = "";
        error = "";
        showForm = False;
        await load();
    }

    async def removeRecipe(id: str) {
        ok: bool = False;
        ok = await delete_recipe(id, username);
        if ok {
            await load();
        }
    }

    <div style={{ padding: "2rem", maxWidth: "1200px", margin: "0 auto" }}>
        <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center", marginBottom: "2rem" }}>
            <h1>My Recipes</h1>
            <button
                onClick={lambda { showForm = not showForm; }}
                style={{ backgroundColor: "#51cf66", color: "white", border: "none", padding: "0.75rem 1.5rem", cursor: "pointer", borderRadius: "4px", fontWeight: "bold", fontSize: "1rem" }}
            >{"Cancel" if showForm else "New Recipe"}</button>
        </div>

        {showForm and <div style={{ backgroundColor: "white", padding: "2rem", borderRadius: "8px", marginBottom: "2rem", boxShadow: "0 2px 8px rgba(0,0,0,0.1)" }}>
            <h2 style={{ marginTop: 0 }}>Add New Recipe</h2>
            <div style={{ marginBottom: "1rem" }}>
                <label style={{ display: "block", marginBottom: "0.5rem", fontWeight: "bold" }}>Title</label>
                <input
                    type="text"
                    placeholder="Recipe title"
                    value={newTitle}
                    onChange={lambda (e: ChangeEvent) { newTitle = e.target.value; error = ""; }}
                    style={{ width: "100%", padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box", fontSize: "1rem" }}
                />
            </div>
            <div style={{ marginBottom: "1rem" }}>
                <label style={{ display: "block", marginBottom: "0.5rem", fontWeight: "bold" }}>Ingredients (one per line)</label>
                <textarea
                    placeholder="1 cup flour&#10;2 eggs&#10;Salt to taste"
                    value={newIngredients}
                    onChange={lambda (e: ChangeEvent) { newIngredients = e.target.value; }}
                    style={{ width: "100%", padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box", fontSize: "1rem", minHeight: "120px", fontFamily: "monospace" }}
                />
            </div>
            <div style={{ marginBottom: "1rem" }}>
                <label style={{ display: "block", marginBottom: "0.5rem", fontWeight: "bold" }}>Instructions</label>
                <textarea
                    placeholder="Step by step instructions..."
                    value={newInstructions}
                    onChange={lambda (e: ChangeEvent) { newInstructions = e.target.value; }}
                    style={{ width: "100%", padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box", fontSize: "1rem", minHeight: "150px" }}
                />
            </div>
            {error and <div style={{ color: "#ff6b6b", marginBottom: "1rem", padding: "0.75rem", backgroundColor: "#ffe0e0", borderRadius: "4px" }}>{error}</div>}
            <button
                onClick={lambda { addRecipe(); }}
                style={{ backgroundColor: "#51cf66", color: "white", border: "none", padding: "0.75rem 1.5rem", cursor: "pointer", borderRadius: "4px", fontWeight: "bold" }}
            >Save Recipe</button>
        </div>}

        {len(recipes) > 0 and <div style={{ display: "grid", gridTemplateColumns: "repeat(auto-fill, minmax(300px, 1fr))", gap: "1.5rem" }}>
            {[
                <div key={jid(r)} style={{ backgroundColor: "white", padding: "1.5rem", borderRadius: "8px", boxShadow: "0 2px 8px rgba(0,0,0,0.1)" }}>
                    <h3 style={{ marginTop: 0, marginBottom: "0.5rem" }}>{r.title}</h3>
                    <p style={{ color: "#666", fontSize: "0.9rem", marginBottom: "1rem" }}>by {r.owner}{r.owner != username and " (shared with you)"}</p>
                    <div style={{ marginBottom: "1rem" }}>
                        <strong>Ingredients:</strong>
                        <ul style={{ marginTop: "0.5rem", paddingLeft: "1.5rem" }}>
                            {[<li key={i}>{r.ingredients[i]}</li> for i in range(len(r.ingredients))]}
                        </ul>
                    </div>
                    <div style={{ display: "flex", gap: "0.5rem" }}>
                        <Link to={"/recipe/" + jid(r)} style={{ flex: 1, backgroundColor: "#4c6ef5", color: "white", padding: "0.5rem", textAlign: "center", textDecoration: "none", borderRadius: "4px", fontSize: "0.9rem" }}>View</Link>
                        {r.owner == username and <button
                            onClick={lambda { removeRecipe(jid(r)); }}
                            style={{ backgroundColor: "#ff6b6b", color: "white", border: "none", padding: "0.5rem 1rem", cursor: "pointer", borderRadius: "4px", fontSize: "0.9rem" }}
                        >Delete</button>}
                    </div>
                </div>
                for r in recipes
            ]}
        </div>}

        {len(recipes) == 0 and <div style={{ textAlign: "center", padding: "3rem", color: "#999" }}>
            <p style={{ fontSize: "1.1rem" }}>No recipes yet. Create your first one!</p>
        </div>}
    </div>
}
