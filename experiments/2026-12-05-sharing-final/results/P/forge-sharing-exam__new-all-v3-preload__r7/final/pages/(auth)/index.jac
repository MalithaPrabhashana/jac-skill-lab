import from "@jac/runtime" { Link, useNavigate }
import from store { Recipe, add_recipe, list_recipes, delete_recipe }

def:pub Home -> JsxPage {
    has recipes: list[Recipe] = [],
        username: str = "",
        title: str = "",
        ingredients: str = "",
        instructions: str = "",
        error: str = "",
        formVisible: bool = False;

    can with entry {
        if not username {
            u: str = localStorage.getItem("recipebox_username") or "";
            if u {
                username = u;
                load();
            }
        }
    }

    async def load {
        recipes = await list_recipes(username);
    }

    async def addRecipe(e: FormEvent) {
        e.preventDefault();
        if not title.strip() or not ingredients.strip() or not instructions.strip() {
            error = "All fields are required";
            return;
        }
        made: Recipe | None = None;
        made = await add_recipe(title, ingredients, instructions, username);
        if made is None {
            error = "Failed to add recipe";
            return;
        }
        error = "";
        title = "";
        ingredients = "";
        instructions = "";
        formVisible = False;
        await load();
    }

    async def removeRecipe(recipe_id: str) {
        ok: bool = await delete_recipe(recipe_id, username);
        if ok {
            await load();
        }
    }

    <div style={{ padding: "2rem", maxWidth: "1200px", margin: "0 auto" }}>
        <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center", marginBottom: "2rem" }}>
            <h1>My Recipes</h1>
            <button onClick={lambda { formVisible = not formVisible; }}
                style={{ padding: "0.75rem 1.5rem", backgroundColor: "#4CAF50", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontSize: "1rem", fontWeight: "bold" }}>
                {formVisible and "Cancel" or "+ Add Recipe"}
            </button>
        </div>

        {formVisible and <form onSubmit={addRecipe}
            style={{ backgroundColor: "white", padding: "1.5rem", borderRadius: "8px", marginBottom: "2rem", boxShadow: "0 2px 10px rgba(0,0,0,0.1)" }}>
            <div style={{ marginBottom: "1rem" }}>
                <label style={{ display: "block", marginBottom: "0.5rem", fontWeight: "bold" }}>Title</label>
                <input type="text" placeholder="Recipe name"
                    value={title}
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                    style={{ width: "100%", padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box", fontSize: "1rem" }}/>
            </div>
            <div style={{ marginBottom: "1rem" }}>
                <label style={{ display: "block", marginBottom: "0.5rem", fontWeight: "bold" }}>Ingredients</label>
                <textarea placeholder="List ingredients, one per line"
                    value={ingredients}
                    onChange={lambda (e: ChangeEvent) { ingredients = e.target.value; }}
                    style={{ width: "100%", padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box", fontSize: "1rem", minHeight: "100px", fontFamily: "monospace" }}/>
            </div>
            <div style={{ marginBottom: "1rem" }}>
                <label style={{ display: "block", marginBottom: "0.5rem", fontWeight: "bold" }}>Instructions</label>
                <textarea placeholder="Step-by-step instructions"
                    value={instructions}
                    onChange={lambda (e: ChangeEvent) { instructions = e.target.value; }}
                    style={{ width: "100%", padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box", fontSize: "1rem", minHeight: "100px" }}/>
            </div>
            {error and <p style={{ color: "red", marginBottom: "1rem" }}>{error}</p>}
            <button type="submit"
                style={{ padding: "0.75rem 2rem", backgroundColor: "#4CAF50", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontSize: "1rem", fontWeight: "bold" }}>
                Save Recipe
            </button>
        </form>}

        {len(recipes) == 0 and <p style={{ textAlign: "center", color: "#666", fontSize: "1.1rem", padding: "2rem" }}>
            No recipes yet. Add one to get started!
        </p> or <div style={{ display: "grid", gridTemplateColumns: "repeat(auto-fill, minmax(300px, 1fr))", gap: "1.5rem" }}>
            {[
                <div key={jid(r)}
                    style={{ backgroundColor: "white", padding: "1.5rem", borderRadius: "8px", boxShadow: "0 2px 10px rgba(0,0,0,0.1)", display: "flex", flexDirection: "column", gap: "1rem" }}>
                    <div>
                        <h3 style={{ margin: "0 0 0.5rem 0" }}>{r.title}</h3>
                        {len(r.shared_with) > 0 and <p style={{ fontSize: "0.85rem", color: "#666", margin: "0.25rem 0" }}>
                            Shared with {len(r.shared_with)} user{(len(r.shared_with) != 1) and "s" or ""}
                        </p>}
                    </div>
                    <div style={{ flex: 1 }}>
                        <p style={{ fontSize: "0.9rem", whiteSpace: "pre-wrap", color: "#333" }}>
                            {r.ingredients}
                        </p>
                    </div>
                    <div style={{ display: "flex", gap: "0.5rem" }}>
                        <Link to={"/recipes/" + jid(r)}
                            style={{ flex: 1, padding: "0.5rem", backgroundColor: "#2196F3", color: "white", textDecoration: "none", textAlign: "center", borderRadius: "4px", fontSize: "0.9rem" }}>
                            View & Share
                        </Link>
                        <button onClick={lambda { removeRecipe(jid(r)); }}
                            style={{ padding: "0.5rem 1rem", backgroundColor: "#f44336", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontSize: "0.9rem", fontWeight: "bold" }}>
                            Delete
                        </button>
                    </div>
                </div>
                for r in recipes
            ]}
        </div>}
    </div>
}
