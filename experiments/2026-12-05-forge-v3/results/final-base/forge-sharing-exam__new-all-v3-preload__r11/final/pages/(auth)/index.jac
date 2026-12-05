import from "@jac/runtime" { Link }
import from store { Recipe, add_recipe, list_my_recipes, delete_recipe }

def:pub HomePage -> JsxPage {
    has recipes: list[Recipe] = [],
        title: str = "",
        ingredients: str = "",
        instructions: str = "",
        error: str = "";

    can with entry { load(); }

    async def load {
        recipes = await list_my_recipes();
    }

    async def addRecipe(e: FormEvent) {
        e.preventDefault();
        if not title.strip() or not ingredients.strip() or not instructions.strip() {
            error = "All fields are required";
            return;
        }
        made: Recipe | None = None;
        made = await add_recipe(title, ingredients, instructions);
        if made is None {
            error = "Failed to add recipe";
            return;
        }
        error = "";
        title = "";
        ingredients = "";
        instructions = "";
        await load();
    }

    async def remove(id: str) {
        await delete_recipe(id);
        await load();
    }

    <div>
        <h1>My Recipes</h1>

        <div style={{ marginBottom: "2rem", padding: "1rem", background: "#f9f9f9", borderRadius: "8px" }}>
            <h2>Add New Recipe</h2>
            <form onSubmit={addRecipe} style={{ display: "flex", flexDirection: "column", gap: "1rem" }}>
                <div>
                    <label style={{ display: "block", marginBottom: "0.5rem", fontWeight: "bold" }}>Title</label>
                    <input
                        type="text"
                        value={title}
                        onChange={lambda (e: ChangeEvent) { title = e.target.value; error = ""; }}
                        placeholder="Recipe name"
                        style={{ width: "100%", padding: "0.75rem", borderRadius: "4px", border: "1px solid #ddd", boxSizing: "border-box" }}
                    />
                </div>
                <div>
                    <label style={{ display: "block", marginBottom: "0.5rem", fontWeight: "bold" }}>Ingredients</label>
                    <textarea
                        value={ingredients}
                        onChange={lambda (e: ChangeEvent) { ingredients = e.target.value; error = ""; }}
                        placeholder="List ingredients (one per line or separated by commas)"
                        style={{ width: "100%", padding: "0.75rem", borderRadius: "4px", border: "1px solid #ddd", boxSizing: "border-box", minHeight: "80px" }}
                    />
                </div>
                <div>
                    <label style={{ display: "block", marginBottom: "0.5rem", fontWeight: "bold" }}>Instructions</label>
                    <textarea
                        value={instructions}
                        onChange={lambda (e: ChangeEvent) { instructions = e.target.value; error = ""; }}
                        placeholder="Cooking instructions"
                        style={{ width: "100%", padding: "0.75rem", borderRadius: "4px", border: "1px solid #ddd", boxSizing: "border-box", minHeight: "100px" }}
                    />
                </div>
                {error and <p style={{ color: "red" }}>{error}</p>}
                <button
                    type="submit"
                    style={{ padding: "0.75rem", background: "#4CAF50", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontWeight: "bold" }}>
                    Add Recipe
                </button>
            </form>
        </div>

        <div>
            <h2>Your Recipes ({len(recipes)})</h2>
            {len(recipes) == 0 and <p style={{ color: "#666" }}>No recipes yet. Add one above!</p>}
            {len(recipes) > 0 and <div style={{ display: "grid", gap: "1rem" }}>
                {[
                    <div key={jid(r)} style={{ background: "white", padding: "1rem", borderRadius: "8px", border: "1px solid #ddd" }}>
                        <div style={{ display: "flex", justifyContent: "space-between", alignItems: "start" }}>
                            <div style={{ flex: 1 }}>
                                <Link to={"/recipe/" + jid(r)} style={{ textDecoration: "none" }}>
                                    <h3 style={{ margin: "0 0 0.5rem 0", color: "#2196F3" }}>{r.title}</h3>
                                </Link>
                                {len(r.shared_with) > 0 and <p style={{ margin: "0", color: "#666", fontSize: "0.9rem" }}>Shared with {str(len(r.shared_with))} user(s)</p> or <p style={{ margin: "0", color: "#666", fontSize: "0.9rem" }}>Private recipe</p>}
                            </div>
                            <button
                                onClick={lambda { remove(jid(r)); }}
                                style={{ padding: "0.5rem 1rem", background: "#f44336", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}>
                                Delete
                            </button>
                        </div>
                    </div>
                    for r in recipes
                ]}
            </div>}
        </div>
    </div>
}
