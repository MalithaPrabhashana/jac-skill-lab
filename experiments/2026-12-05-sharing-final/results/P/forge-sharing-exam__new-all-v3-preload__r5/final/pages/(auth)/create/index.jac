import from "@jac/runtime" { Link, useNavigate }
import from store { add_recipe }

def:pub CreatePage -> JsxPage {
    has title: str = "",
        ingredients: str = "",
        instructions: str = "",
        error: str = "";

    nav = useNavigate();

    async def save {
        if not title.strip() { error = "Title required"; return; }
        if not ingredients.strip() { error = "Ingredients required"; return; }
        if not instructions.strip() { error = "Instructions required"; return; }

        result = await add_recipe(title, ingredients, instructions, "user");
        if result is None {
            error = "Failed to create recipe";
            return;
        }

        nav("/");
    }

    <div style={{"maxWidth": "600px", "margin": "0 auto"}}>
        <Link to="/" style={{"textDecoration": "none", "color": "#0066cc"}}>← Back</Link>

        <h1 style={{"marginTop": "30px"}}>New Recipe</h1>

        <div style={{"marginBottom": "20px"}}>
            <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>Title</label>
            <input
                placeholder="Recipe name"
                value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                style={{"width": "100%", "padding": "10px", "border": "1px solid #ccc", "borderRadius": "4px", "fontSize": "16px", "boxSizing": "border-box"}}
            />
        </div>

        <div style={{"marginBottom": "20px"}}>
            <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>Ingredients</label>
            <textarea
                placeholder="List ingredients (one per line)"
                value={ingredients}
                onChange={lambda (e: ChangeEvent) { ingredients = e.target.value; }}
                style={{"width": "100%", "padding": "10px", "border": "1px solid #ccc", "borderRadius": "4px", "fontSize": "16px", "minHeight": "120px", "fontFamily": "system-ui", "boxSizing": "border-box"}}
            />
        </div>

        <div style={{"marginBottom": "20px"}}>
            <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>Instructions</label>
            <textarea
                placeholder="Step by step instructions"
                value={instructions}
                onChange={lambda (e: ChangeEvent) { instructions = e.target.value; }}
                style={{"width": "100%", "padding": "10px", "border": "1px solid #ccc", "borderRadius": "4px", "fontSize": "16px", "minHeight": "150px", "fontFamily": "system-ui", "boxSizing": "border-box"}}
            />
        </div>

        {error and <p style={{"color": "#ff6b6b", "marginBottom": "15px"}}>{error}</p>}

        <div style={{"display": "flex", "gap": "10px"}}>
            <button
                onClick={lambda { save(); }}
                style={{"padding": "10px 30px", "background": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "16px"}}
            >
                Save Recipe
            </button>
            <Link to="/" style={{"padding": "10px 30px", "background": "#ddd", "color": "#333", "textDecoration": "none", "borderRadius": "4px", "display": "flex", "alignItems": "center"}}>
                Cancel
            </Link>
        </div>
    </div>
}
