import from "@jac/runtime" { useNavigate, Link }
import from store { add_recipe }

def:pub NewRecipePage -> JsxPage {
    has title: str = "",
        ingredients: str = "",
        instructions: str = "",
        error: str = "";

    nav = useNavigate();

    async def save {
        if not title.strip() or not ingredients.strip() or not instructions.strip() {
            error = "All fields are required";
            return;
        }
        result = await add_recipe(title, ingredients, instructions);
        if result is None {
            error = "Failed to save recipe";
            return;
        }
        nav("/");
    }

    <div style={{ maxWidth: "600px", margin: "20px auto" }}>
        <h1>New Recipe</h1>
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
            <Link to="/" style={{ padding: "10px 20px", backgroundColor: "#6c757d", color: "white", textDecoration: "none", borderRadius: "4px", cursor: "pointer" }}>Cancel</Link>
        </div>
    </div>
}
