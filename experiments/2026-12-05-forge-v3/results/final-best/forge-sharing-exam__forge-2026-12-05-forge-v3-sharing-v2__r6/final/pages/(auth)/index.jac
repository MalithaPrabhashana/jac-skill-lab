import from "@jac/runtime" { Link }
import from store { Recipe, add_recipe, list_recipes, remove_recipe }

def:pub HomePage -> JsxPage {
    has recipes: list[Recipe] = [],
        title: str = "",
        ingredients: str = "",
        instructions: str = "",
        error: str = "";

    can with entry { load(); }

    async def load {
        recipes = await list_recipes();
    }

    async def addRecipe(e: FormEvent) {
        e.preventDefault();
        if not title.strip() {
            error = "Title is required";
            return;
        }
        if not ingredients.strip() {
            error = "Ingredients are required";
            return;
        }
        if not instructions.strip() {
            error = "Instructions are required";
            return;
        }

        ingredientList: list[str] = [ing.strip() for ing in ingredients.split("\n") if ing.strip()];
        made: Recipe | None = None;
        made = await add_recipe(title, ingredientList, instructions);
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

    async def deleteRecipe(id: str) {
        await remove_recipe(id);
        await load();
    }

    <div style={{ maxWidth: "800px", margin: "0 auto" }}>
        <h2>My Recipes</h2>

        <div style={{ marginBottom: "30px", border: "1px solid #ccc", padding: "20px", borderRadius: "5px" }}>
            <h3>Add New Recipe</h3>
            <form onSubmit={addRecipe} style={{ display: "flex", flexDirection: "column", gap: "10px" }}>
                <input placeholder="Recipe Title" value={title}
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                    style={{ padding: "8px", fontSize: "16px" }}/>
                <textarea placeholder="Ingredients (one per line)" value={ingredients}
                    onChange={lambda (e: ChangeEvent) { ingredients = e.target.value; }}
                    style={{ padding: "8px", fontSize: "16px", minHeight: "100px", fontFamily: "monospace" }}/>
                <textarea placeholder="Instructions" value={instructions}
                    onChange={lambda (e: ChangeEvent) { instructions = e.target.value; }}
                    style={{ padding: "8px", fontSize: "16px", minHeight: "120px", fontFamily: "monospace" }}/>
                {error and <p style={{ color: "red" }}>{error}</p>}
                <button type="submit" style={{ padding: "10px", fontSize: "16px", cursor: "pointer" }}>
                    Add Recipe
                </button>
            </form>
        </div>

        <div>
            {len(recipes) == 0 and <p>No recipes yet. Add one above!</p>}
            {[
                <div key={jid(r)} style={{ marginBottom: "15px", border: "1px solid #ddd", padding: "15px", borderRadius: "5px" }}>
                    <h3><Link to={"/recipes/" + jid(r)}>{r.title}</Link></h3>
                    <p><strong>Ingredients:</strong></p>
                    <ul>
                        {[<li key={ing}>{ing}</li> for ing in r.ingredients]}
                    </ul>
                    <p><strong>Instructions:</strong></p>
                    <p style={{ whiteSpace: "pre-wrap" }}>{r.instructions}</p>
                    <div style={{ marginTop: "10px", display: "flex", gap: "10px" }}>
                        <Link to={"/recipes/" + jid(r)} style={{ padding: "5px 10px", backgroundColor: "#0066cc", color: "white", textDecoration: "none", borderRadius: "3px" }}>Manage Sharing</Link>
                        <button onClick={lambda { deleteRecipe(jid(r)); }} style={{ padding: "5px 10px", backgroundColor: "#cc0000", color: "white", cursor: "pointer", border: "none", borderRadius: "3px" }}>Delete</button>
                    </div>
                </div>
                for r in recipes
            ]}
        </div>
    </div>
}
