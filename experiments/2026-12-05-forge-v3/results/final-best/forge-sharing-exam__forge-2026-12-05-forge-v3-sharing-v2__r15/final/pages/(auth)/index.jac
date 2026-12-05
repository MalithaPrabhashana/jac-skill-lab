import from "@jac/runtime" { Link, useNavigate }
import from store { Recipe, add_recipe, list_recipes, shared_with_me }

def:pub RecipeListPage -> JsxPage {
    has recipes: list[Recipe] = [],
        sharedRecipes: list[dict[str, str]] = [],
        title: str = "",
        ingredients: str = "",
        instructions: str = "",
        error: str = "",
        showForm: bool = False;

    can with entry { load(); }

    async def load {
        recipes = await list_recipes();
        shared: list[dict[str, str]] = [];
        shared = await shared_with_me();
        sharedRecipes = shared;
    }

    async def addRecipe(e: FormEvent) {
        e.preventDefault();
        made: Recipe | None = None;
        made = await add_recipe(title, ingredients, instructions);
        if made is None {
            error = "All fields are required";
            return;
        }
        error = "";
        title = "";
        ingredients = "";
        instructions = "";
        showForm = False;
        await load();
    }

    <div>
        <h1>My Recipes</h1>

        {not showForm and <button
            onClick={lambda { showForm = True; }}
            style={{ marginBottom: "20px", padding: "10px 15px", cursor: "pointer", backgroundColor: "#0066cc", color: "white", border: "none", borderRadius: "4px" }}
        >
            Add New Recipe
        </button>}

        {showForm and <form
            onSubmit={addRecipe}
            style={{ border: "1px solid #ddd", padding: "15px", marginBottom: "20px", borderRadius: "8px", backgroundColor: "#f9f9f9" }}
        >
            <input
                placeholder="Recipe Title"
                value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                style={{ width: "100%", padding: "8px", marginBottom: "10px", boxSizing: "border-box" }}
            />
            <textarea
                placeholder="Ingredients (one per line)"
                value={ingredients}
                onChange={lambda (e: ChangeEvent) { ingredients = e.target.value; }}
                style={{ width: "100%", padding: "8px", marginBottom: "10px", boxSizing: "border-box", minHeight: "80px" }}
            />
            <textarea
                placeholder="Instructions"
                value={instructions}
                onChange={lambda (e: ChangeEvent) { instructions = e.target.value; }}
                style={{ width: "100%", padding: "8px", marginBottom: "10px", boxSizing: "border-box", minHeight: "100px" }}
            />
            {error and <p style={{ color: "#cc0000", marginBottom: "10px" }}>{error}</p>}
            <div style={{ display: "flex", gap: "10px" }}>
                <button
                    type="submit"
                    style={{ padding: "10px 15px", cursor: "pointer", backgroundColor: "#0066cc", color: "white", border: "none", borderRadius: "4px" }}
                >
                    Save Recipe
                </button>
                <button
                    type="button"
                    onClick={lambda { showForm = False; title = ""; ingredients = ""; instructions = ""; error = ""; }}
                    style={{ padding: "10px 15px", cursor: "pointer", backgroundColor: "#999", color: "white", border: "none", borderRadius: "4px" }}
                >
                    Cancel
                </button>
            </div>
        </form>}

        <div>
            <h2>My Recipes ({len(recipes)})</h2>
            {len(recipes) == 0 and <p>No recipes yet. Add one to get started!</p>}
            {len(recipes) > 0 and <ul style={{ listStyle: "none", padding: 0 }}>
                {[
                    <li key={jid(r)} style={{ marginBottom: "10px" }}>
                        <Link
                            to={"/recipes/" + jid(r)}
                            style={{ textDecoration: "none", color: "#0066cc", fontSize: "16px" }}
                        >
                            {r.title}
                        </Link>
                    </li>
                    for r in recipes
                ]}
            </ul>}
        </div>

        <div style={{ marginTop: "30px" }}>
            <h2>Recipes Shared With Me ({len(sharedRecipes)})</h2>
            {len(sharedRecipes) == 0 and <p>No recipes shared with you yet.</p>}
            {len(sharedRecipes) > 0 and <ul style={{ listStyle: "none", padding: 0 }}>
                {[
                    <li key={sr["id"]} style={{ marginBottom: "10px" }}>
                        <Link
                            to={"/recipes/" + sr["id"]}
                            style={{ textDecoration: "none", color: "#0066cc", fontSize: "16px" }}
                        >
                            {sr["title"]} (by {sr["owner"]})
                        </Link>
                    </li>
                    for sr in sharedRecipes
                ]}
            </ul>}
        </div>
    </div>
}
