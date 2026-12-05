import from "@jac/runtime" { Link }
import from store { Recipe, list_all_recipes, add_recipe, get_recipe_owner }

def:pub RecipeList -> JsxPage {
    has recipes: list[Recipe] = [],
        title: str = "",
        ingredients: str = "",
        instructions: str = "",
        error: str = "",
        showForm: bool = False;

    can with entry { load(); }

    async def load {
        recipes = await list_all_recipes();
    }

    async def addRecipe {
        if not title.strip() or not ingredients.strip() or not instructions.strip() {
            error = "All fields are required";
            return;
        }

        ing_list: list[str] = [i.strip() for i in ingredients.split(",")];
        created: Recipe | None = None;
        created = await add_recipe(title, ing_list, instructions);

        if created is None {
            error = "Failed to add recipe";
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
        {showForm and <button onClick={lambda { showForm = False; }} style={{ marginBottom: "20px", padding: "8px 16px", cursor: "pointer" }}>Cancel</button>}
        {not showForm and <button onClick={lambda { showForm = True; }} style={{ marginBottom: "20px", padding: "8px 16px", cursor: "pointer" }}>Add Recipe</button>}

        {showForm and <div style={{ border: "1px solid #ddd", padding: "20px", marginBottom: "20px", borderRadius: "4px" }}>
            <h2>New Recipe</h2>
            <div style={{ display: "flex", flexDirection: "column", gap: "10px" }}>
                <input placeholder="Title" value={title}
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                    style={{ padding: "8px" }}/>
                <textarea placeholder="Ingredients (comma-separated)" value={ingredients}
                    onChange={lambda (e: ChangeEvent) { ingredients = e.target.value; }}
                    style={{ padding: "8px", minHeight: "60px" }}/>
                <textarea placeholder="Instructions" value={instructions}
                    onChange={lambda (e: ChangeEvent) { instructions = e.target.value; }}
                    style={{ padding: "8px", minHeight: "100px" }}/>
                <button onClick={lambda { addRecipe(); }} style={{ padding: "8px", cursor: "pointer" }}>Save Recipe</button>
                {error and <p style={{ color: "red" }}>{error}</p>}
            </div>
        </div>}

        <div>
            {len(recipes) == 0 and <p>No recipes yet. Add one to get started!</p>}
            {[
                <div key={jid(r)} style={{ border: "1px solid #ddd", padding: "15px", marginBottom: "15px", borderRadius: "4px" }}>
                    <Link to={"/recipe/" + jid(r)} style={{ textDecoration: "none", color: "inherit" }}>
                        <h3 style={{ margin: "0 0 5px 0" }}>{r.title}</h3>
                    </Link>
                    <p style={{ margin: "5px 0", color: "#666", fontSize: "14px" }}>
                        {len(r.ingredients)} ingredients
                    </p>
                    <Link to={"/recipe/" + jid(r)} style={{ color: "#0066cc", textDecoration: "none" }}>View</Link>
                </div>
                for r in recipes
            ]}
        </div>
    </div>
}