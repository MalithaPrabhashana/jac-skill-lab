import from "@jac/runtime" { useNavigate }
import from store { add_recipe }

def:pub NewRecipePage -> JsxPage {
    has title: str = "";
    has ingredients: str = "";
    has instructions: str = "";
    has error: str = "";

    nav = useNavigate();

    async def save(e: FormEvent) {
        e.preventDefault();
        if not title.strip() {
            error = "Title required";
            return;
        }
        if not ingredients.strip() {
            error = "Ingredients required";
            return;
        }
        if not instructions.strip() {
            error = "Instructions required";
            return;
        }
        made = await add_recipe(title, ingredients, instructions);
        if made is None {
            error = "Failed to save recipe";
            return;
        }
        nav("/");
    }

    <div style={{"maxWidth": "600px", "margin": "0 auto"}}>
        <h1>New Recipe</h1>
        <form onSubmit={save} style={{"display": "flex", "flexDirection": "column", "gap": "15px"}}>
            <div>
                <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>Title:</label>
                <input
                    type="text"
                    placeholder="Recipe title"
                    value={title}
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                    style={{"width": "100%", "padding": "8px", "boxSizing": "border-box"}}
                />
            </div>
            <div>
                <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>Ingredients (one per line or comma-separated):</label>
                <textarea
                    placeholder="Enter ingredients..."
                    value={ingredients}
                    onChange={lambda (e: ChangeEvent) { ingredients = e.target.value; }}
                    style={{"width": "100%", "padding": "8px", "boxSizing": "border-box", "minHeight": "120px", "fontFamily": "system-ui"}}
                />
            </div>
            <div>
                <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>Instructions:</label>
                <textarea
                    placeholder="Enter instructions..."
                    value={instructions}
                    onChange={lambda (e: ChangeEvent) { instructions = e.target.value; }}
                    style={{"width": "100%", "padding": "8px", "boxSizing": "border-box", "minHeight": "150px", "fontFamily": "system-ui"}}
                />
            </div>
            {error and <p style={{"color": "red"}}>{error}</p>}
            <div style={{"display": "flex", "gap": "10px"}}>
                <button type="submit" style={{"padding": "10px 20px", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Save Recipe</button>
                <button type="button" onClick={lambda { nav("/"); }} style={{"padding": "10px 20px", "backgroundColor": "#ddd", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Cancel</button>
            </div>
        </form>
    </div>
}
