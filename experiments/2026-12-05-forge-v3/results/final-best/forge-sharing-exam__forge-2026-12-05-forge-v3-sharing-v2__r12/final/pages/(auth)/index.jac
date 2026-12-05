import from "@jac/runtime" { Link }
import from store { Recipe, add_recipe, list_recipes, list_shared_recipes }

def:pub HomePage -> JsxPage {
    has recipes: list[Recipe] = [],
        shared: list[Recipe] = [],
        title: str = "",
        ingredients: str = "",
        instructions: str = "",
        error: str = "",
        showForm: bool = False;

    can with entry { load(); }

    async def load {
        recipes = await list_recipes();
        shared = await list_shared_recipes();
    }

    async def addRecipe(e: FormEvent) {
        e.preventDefault();
        if not title.strip() {
            error = "Title is required";
            return;
        }
        result: Recipe | None = None;
        result = await add_recipe(title, ingredients, instructions);
        if result is None {
            error = "Failed to add recipe";
            return;
        }
        title = "";
        ingredients = "";
        instructions = "";
        error = "";
        showForm = False;
        await load();
    }

    <div>
        <h1>My Recipes</h1>
        <button onClick={lambda { showForm = not showForm; }} style={{ padding: "8px 16px", marginBottom: "15px" }}>
            {"Cancel" if showForm else "Add Recipe"}
        </button>

        {showForm and <form onSubmit={addRecipe} style={{ border: "1px solid #ddd", padding: "15px", marginBottom: "20px", borderRadius: "8px" }}>
            <input placeholder="Title" value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                style={{ display: "block", width: "100%", padding: "8px", marginBottom: "10px", boxSizing: "border-box" }}/>
            <textarea placeholder="Ingredients" value={ingredients}
                onChange={lambda (e: ChangeEvent) { ingredients = e.target.value; }}
                style={{ display: "block", width: "100%", padding: "8px", marginBottom: "10px", minHeight: "80px", boxSizing: "border-box" }}/>
            <textarea placeholder="Instructions" value={instructions}
                onChange={lambda (e: ChangeEvent) { instructions = e.target.value; }}
                style={{ display: "block", width: "100%", padding: "8px", marginBottom: "10px", minHeight: "100px", boxSizing: "border-box" }}/>
            {error and <p style={{ color: "red" }}>{error}</p>}
            <button type="submit" style={{ padding: "8px 16px", backgroundColor: "#4CAF50", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}>Save</button>
        </form>}

        <h2>Your Recipes</h2>
        {len(recipes) == 0 and <p>No recipes yet. Add one to get started!</p>}
        <div>
            {[
                <div key={jid(r)} style={{ border: "1px solid #ddd", padding: "12px", marginBottom: "10px", borderRadius: "4px" }}>
                    <Link to={"/recipe/" + jid(r)} style={{ textDecoration: "none", color: "#2196F3", fontSize: "1.1em", fontWeight: "bold" }}>{r.title}</Link>
                </div>
                for r in recipes
            ]}
        </div>

        {len(shared) > 0 and <>
            <h2 style={{ marginTop: "30px" }}>Shared With Me</h2>
            <div>
                {[
                    <div key={jid(s)} style={{ border: "1px solid #e0e0e0", padding: "12px", marginBottom: "10px", borderRadius: "4px", backgroundColor: "#f9f9f9" }}>
                        <div style={{ color: "#666", fontSize: "0.9em", marginBottom: "5px" }}>Shared recipe</div>
                        <div style={{ fontSize: "1.1em", fontWeight: "bold" }}>{s.title}</div>
                    </div>
                    for s in shared
                ]}
            </div>
        </>}
    </div>
}
