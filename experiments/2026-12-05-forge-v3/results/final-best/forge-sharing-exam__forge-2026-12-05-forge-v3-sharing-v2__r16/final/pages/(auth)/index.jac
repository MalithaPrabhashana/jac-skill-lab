import from "@jac/runtime" { Link }
import from store { Recipe, list_my_recipes, add_recipe }

def:pub Home -> JsxPage {
    has recipes: list[Recipe] = [],
        title: str = "",
        ingredients: str = "",
        instructions: str = "",
        error: str = "",
        showForm: bool = False;

    can with entry { load(); }

    async def load {
        recipes = await list_my_recipes();
    }

    async def add {
        error = "";
        if not title.strip() {
            error = "Title is required";
            return;
        }
        made: Recipe | None = None;
        made = await add_recipe(title, ingredients, instructions);
        if made is None {
            error = "Failed to add recipe";
            return;
        }
        title = "";
        ingredients = "";
        instructions = "";
        showForm = False;
        await load();
    }

    <div>
        <h1>My Recipes</h1>
        {not showForm and <button onClick={lambda { showForm = True; }} style={{ marginBottom: "20px", padding: "10px 20px", backgroundColor: "#4CAF50", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}>
            + Add Recipe
        </button>}

        {showForm and <div style={{ border: "1px solid #ddd", padding: "20px", marginBottom: "20px", borderRadius: "8px", backgroundColor: "#f9f9f9" }}>
            <h2>New Recipe</h2>
            <div style={{ marginBottom: "15px" }}>
                <label style={{ display: "block", marginBottom: "5px", fontWeight: "bold" }}>Title</label>
                <input type="text" placeholder="Recipe title" value={title}
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                    style={{ width: "100%", padding: "8px", boxSizing: "border-box", marginBottom: "10px" }}/>
            </div>
            <div style={{ marginBottom: "15px" }}>
                <label style={{ display: "block", marginBottom: "5px", fontWeight: "bold" }}>Ingredients</label>
                <textarea placeholder="One ingredient per line" value={ingredients}
                    onChange={lambda (e: ChangeEvent) { ingredients = e.target.value; }}
                    style={{ width: "100%", padding: "8px", boxSizing: "border-box", marginBottom: "10px", minHeight: "100px", fontFamily: "monospace" }}/>
            </div>
            <div style={{ marginBottom: "15px" }}>
                <label style={{ display: "block", marginBottom: "5px", fontWeight: "bold" }}>Instructions</label>
                <textarea placeholder="Step-by-step instructions" value={instructions}
                    onChange={lambda (e: ChangeEvent) { instructions = e.target.value; }}
                    style={{ width: "100%", padding: "8px", boxSizing: "border-box", marginBottom: "10px", minHeight: "100px", fontFamily: "monospace" }}/>
            </div>
            {error and <p style={{ color: "red", marginBottom: "15px" }}>{error}</p>}
            <div style={{ display: "flex", gap: "10px" }}>
                <button onClick={lambda { add(); }} style={{ padding: "10px 20px", backgroundColor: "#4CAF50", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}>
                    Save Recipe
                </button>
                <button onClick={lambda { showForm = False; }} style={{ padding: "10px 20px", backgroundColor: "#ccc", color: "black", border: "none", borderRadius: "4px", cursor: "pointer" }}>
                    Cancel
                </button>
            </div>
        </div>}

        {len(recipes) == 0 and not showForm and <p style={{ color: "#666" }}>No recipes yet. Create one to get started!</p>}

        <div style={{ display: "grid", gridTemplateColumns: "repeat(auto-fill, minmax(300px, 1fr))", gap: "15px" }}>
            {[
                <div key={jid(r)} style={{ border: "1px solid #ddd", padding: "15px", borderRadius: "8px", boxShadow: "0 2px 4px rgba(0,0,0,0.1)" }}>
                    <h3 style={{ margin: "0 0 10px 0" }}>{r.title}</h3>
                    <p style={{ margin: "5px 0", color: "#666", fontSize: "0.9em" }}>
                        Ingredients: {len(r.ingredients.split("\n"))} items
                    </p>
                    <Link to={"/recipe/" + jid(r)} style={{ display: "block", marginTop: "10px", padding: "8px", textAlign: "center", backgroundColor: "#0066cc", color: "white", textDecoration: "none", borderRadius: "4px" }}>
                        View Details
                    </Link>
                </div>
                for r in recipes
            ]}
        </div>
    </div>
}
