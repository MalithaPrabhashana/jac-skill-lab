import from "@jac/runtime" { Link, useNavigate }
import from store { Recipe, add_recipe }

def:pub NewRecipePage -> JsxPage {
    has title: str = "",
        ingredients: str = "",
        instructions: str = "",
        error: str = "",
        username: str = "testuser";

    nav = useNavigate();

    async def save {
        made: Recipe | None = None;
        made = await add_recipe(username, title, ingredients, instructions);
        if made is None {
            error = "Please fill in all fields";
            return;
        }
        nav("/");
    }

    <div style={{ maxWidth: "600px", margin: "0 auto" }}>
        <Link to="/" style={{ textDecoration: "none", color: "#2196F3", marginBottom: "20px", display: "block" }}>← Back</Link>

        <h1>New Recipe</h1>

        <div style={{ marginBottom: "15px" }}>
            <label style={{ display: "block", marginBottom: "5px" }}>Title:</label>
            <input type="text" placeholder="Recipe title" value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                style={{ width: "100%", padding: "8px", boxSizing: "border-box", borderRadius: "4px", border: "1px solid #ddd" }}/>
        </div>

        <div style={{ marginBottom: "15px" }}>
            <label style={{ display: "block", marginBottom: "5px" }}>Ingredients:</label>
            <textarea placeholder="One ingredient per line" value={ingredients}
                onChange={lambda (e: ChangeEvent) { ingredients = e.target.value; }}
                style={{ width: "100%", padding: "8px", boxSizing: "border-box", borderRadius: "4px", border: "1px solid #ddd", minHeight: "100px", fontFamily: "monospace" }}/>
        </div>

        <div style={{ marginBottom: "15px" }}>
            <label style={{ display: "block", marginBottom: "5px" }}>Instructions:</label>
            <textarea placeholder="Step-by-step instructions" value={instructions}
                onChange={lambda (e: ChangeEvent) { instructions = e.target.value; }}
                style={{ width: "100%", padding: "8px", boxSizing: "border-box", borderRadius: "4px", border: "1px solid #ddd", minHeight: "120px", fontFamily: "monospace" }}/>
        </div>

        {error and <p style={{ color: "red", marginBottom: "10px" }}>{error}</p>}

        <div style={{ display: "flex", gap: "10px" }}>
            <button onClick={lambda { save(); }} style={{ flex: 1, padding: "10px", backgroundColor: "#4CAF50", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontSize: "1em" }}>Save Recipe</button>
            <Link to="/" style={{ flex: 1, padding: "10px", backgroundColor: "#ccc", color: "black", textDecoration: "none", borderRadius: "4px", textAlign: "center" }}>Cancel</Link>
        </div>
    </div>
}
