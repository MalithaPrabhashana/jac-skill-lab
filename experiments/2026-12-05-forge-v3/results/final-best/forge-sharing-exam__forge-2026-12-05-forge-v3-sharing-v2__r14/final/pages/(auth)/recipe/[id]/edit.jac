import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Recipe, get_recipe, update_recipe }

def:pub EditRecipePage -> JsxPage {
    has recipe: Recipe | None = None,
        title: str = "",
        ingredients: str = "",
        instructions: str = "",
        error: str = "";

    params = useParams();
    recipeId: str = params["id"];
    nav = useNavigate();

    can with [recipeId] entry { load(); }

    async def load {
        recipe = await get_recipe(recipeId);
        if recipe is not None {
            title = recipe.title;
            ingredients = recipe.ingredients;
            instructions = recipe.instructions;
        }
    }

    async def save {
        if not title.strip() or not ingredients.strip() or not instructions.strip() {
            error = "All fields are required";
            return;
        }
        ok = await update_recipe(recipeId, title, ingredients, instructions);
        if ok {
            nav("/recipe/" + recipeId);
        } else {
            error = "Failed to update recipe";
        }
    }

    <div>
    {recipe is not None and <div style={{ maxWidth: "600px", margin: "20px auto" }}>
        <h1>Edit Recipe</h1>
        {error and <p style={{ color: "red" }}>{error}</p>}
        <div style={{ marginBottom: "15px" }}>
            <label style={{ display: "block", marginBottom: "5px" }}>Title</label>
            <input type="text" value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                style={{ width: "100%", padding: "8px", boxSizing: "border-box" }}/>
        </div>
        <div style={{ marginBottom: "15px" }}>
            <label style={{ display: "block", marginBottom: "5px" }}>Ingredients (one per line)</label>
            <textarea value={ingredients}
                onChange={lambda (e: ChangeEvent) { ingredients = e.target.value; }}
                style={{ width: "100%", padding: "8px", boxSizing: "border-box", minHeight: "150px" }}/>
        </div>
        <div style={{ marginBottom: "15px" }}>
            <label style={{ display: "block", marginBottom: "5px" }}>Instructions</label>
            <textarea value={instructions}
                onChange={lambda (e: ChangeEvent) { instructions = e.target.value; }}
                style={{ width: "100%", padding: "8px", boxSizing: "border-box", minHeight: "150px" }}/>
        </div>
        <div style={{ display: "flex", gap: "10px" }}>
            <button onClick={lambda { save(); }} style={{ padding: "10px 20px", backgroundColor: "#28a745", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}>Save</button>
            <Link to={"/recipe/" + recipeId} style={{ padding: "10px 20px", backgroundColor: "#6c757d", color: "white", textDecoration: "none", borderRadius: "4px" }}>Cancel</Link>
        </div>
    </div>}
    {recipe is None and <div style={{ maxWidth: "600px", margin: "20px auto" }}>
        <p>Recipe not found</p>
        <Link to="/" style={{ color: "#007bff" }}>Back to recipes</Link>
    </div>}
    </div>
}
