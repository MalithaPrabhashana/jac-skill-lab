import from "@jac/runtime" { Link, useNavigate }
import from store { Recipe, add_recipe, list_my_recipes }

def:pub Home -> JsxPage {
    has recipes: list[Recipe] = [];
    has newTitle: str = "";
    has error: str = "";

    nav = useNavigate();

    can with entry { load(); }

    async def load {
        recipes = await list_my_recipes();
    }

    async def addRecipe {
        if not newTitle.strip() {
            error = "Title is required";
            return;
        }
        made = await add_recipe(newTitle, "", "");
        if made is None {
            error = "Failed to add recipe";
            return;
        }
        newTitle = "";
        error = "";
        await load();
    }

    <div>
        <h1>My Recipes</h1>

        <div style={{ backgroundColor: "white", padding: "2rem", borderRadius: "8px", boxShadow: "0 2px 8px rgba(0,0,0,0.1)", marginBottom: "2rem" }}>
            <h2>Add New Recipe</h2>
            <input
                placeholder="Recipe title"
                value={newTitle}
                onChange={lambda (e: ChangeEvent) { newTitle = e.target.value; }}
                style={{ width: "100%", padding: "0.75rem", marginBottom: "1rem", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box", fontSize: "1rem" }}
            />
            {error and <p style={{ color: "#e74c3c", marginBottom: "1rem" }}>{error}</p>}
            <button
                onClick={lambda { addRecipe(); }}
                style={{ padding: "0.75rem 1.5rem", backgroundColor: "#27ae60", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontWeight: "bold" }}
            >
                Create Recipe
            </button>
        </div>

        <div>
            {len(recipes) == 0 and <p style={{ color: "#7f8c8d", fontSize: "1.1rem" }}>No recipes yet. Create one to get started!</p>}
            {len(recipes) > 0 and <div>
                {[
                    <div key={jid(r)} style={{ backgroundColor: "white", padding: "1.5rem", marginBottom: "1rem", borderRadius: "8px", boxShadow: "0 2px 8px rgba(0,0,0,0.1)" }}>
                        <h3 style={{ marginTop: "0", marginBottom: "0.5rem" }}>{r.title}</h3>
                        <p style={{ color: "#7f8c8d", fontSize: "0.9rem", marginBottom: "1rem" }}>ID: {jid(r)}</p>
                        <Link
                            to={"/recipe/" + jid(r)}
                            style={{ color: "#3498db", textDecoration: "none", fontWeight: "bold", marginRight: "1rem" }}
                        >
                            Edit & Share
                        </Link>
                    </div>
                    for r in recipes
                ]}
            </div>}
        </div>
    </div>
}
