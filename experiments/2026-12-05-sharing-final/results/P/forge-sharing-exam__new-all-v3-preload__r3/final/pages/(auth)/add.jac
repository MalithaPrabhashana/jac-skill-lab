import from "@jac/runtime" { Link, useNavigate }
import from store { Recipe, create_recipe }

def:pub AddRecipePage -> JsxPage {
    has title: str = "",
        ingredients: str = "",
        instructions: str = "",
        error: str = "",
        isLoading: bool = False,
        username: str = "user";

    nav = useNavigate();

    async def add_recipe {
        if not title.strip() or not ingredients.strip() or not instructions.strip() {
            error = "All fields are required";
            return;
        }
        isLoading = True;
        made: Recipe | None = None;
        made = await create_recipe(username, title.strip(), ingredients.strip(), instructions.strip());
        isLoading = False;
        if made is None {
            error = "Failed to create recipe";
            return;
        }
        nav("/");
    }

    <div style={{ fontFamily: "system-ui, sans-serif", maxWidth: "600px", margin: "20px auto" }}>
        <h2>Add New Recipe</h2>
        <form onSubmit={lambda (e: FormEvent) {
            e.preventDefault();
            add_recipe();
        }}>
            <div style={{ marginBottom: "15px" }}>
                <label style={{ display: "block", marginBottom: "5px" }}>Recipe Title</label>
                <input placeholder="e.g., Pasta Carbonara" value={title}
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                    style={{ width: "100%", padding: "10px", boxSizing: "border-box", border: "1px solid #ccc", borderRadius: "4px" }}/>
            </div>
            <div style={{ marginBottom: "15px" }}>
                <label style={{ display: "block", marginBottom: "5px" }}>Ingredients</label>
                <textarea placeholder="Enter ingredients (one per line)" value={ingredients}
                    onChange={lambda (e: ChangeEvent) { ingredients = e.target.value; }}
                    rows={6}
                    style={{ width: "100%", padding: "10px", boxSizing: "border-box", border: "1px solid #ccc", borderRadius: "4px", fontFamily: "monospace" }}/>
            </div>
            <div style={{ marginBottom: "15px" }}>
                <label style={{ display: "block", marginBottom: "5px" }}>Instructions</label>
                <textarea placeholder="Enter cooking instructions" value={instructions}
                    onChange={lambda (e: ChangeEvent) { instructions = e.target.value; }}
                    rows={6}
                    style={{ width: "100%", padding: "10px", boxSizing: "border-box", border: "1px solid #ccc", borderRadius: "4px", fontFamily: "monospace" }}/>
            </div>
            {error and <p style={{ color: "red", marginBottom: "10px" }}>{error}</p>}
            <div style={{ display: "flex", gap: "10px" }}>
                <button type="submit" disabled={isLoading} style={{ padding: "10px 20px", cursor: "pointer", backgroundColor: "#0066cc", color: "white", border: "none", borderRadius: "4px" }}>Save Recipe</button>
                <Link to="/" style={{ padding: "10px 20px", backgroundColor: "#f0f0f0", border: "1px solid #ccc", borderRadius: "4px", textDecoration: "none" }}>Cancel</Link>
            </div>
        </form>
    </div>
}
