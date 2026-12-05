import from "@jac/runtime" { Link, useNavigate }
import from store { add_recipe, Recipe }

def:pub NewRecipePage -> JsxPage {
    has title: str = "",
        ingredients: str = "",
        instructions: str = "",
        error: str = "";

    nav = useNavigate();

    async def save {
        made: Recipe | None = None;
        made = await add_recipe(title, ingredients, instructions);
        if made is None {
            error = "Please fill in all fields";
            return;
        }
        nav("/");
    }

    <div style={{"maxWidth": "600px", "margin": "20px auto"}}>
        <h2>New Recipe</h2>
        <div style={{"display": "flex", "flexDirection": "column", "gap": "15px"}}>
            <div>
                <label style={{"display": "block", "marginBottom": "5px"}}>Title</label>
                <input type="text" value={title}
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                    style={{"width": "100%", "padding": "10px", "fontSize": "16px", "border": "1px solid #ccc", "borderRadius": "4px", "boxSizing": "border-box"}}/>
            </div>
            <div>
                <label style={{"display": "block", "marginBottom": "5px"}}>Ingredients</label>
                <textarea value={ingredients}
                    onChange={lambda (e: ChangeEvent) { ingredients = e.target.value; }}
                    style={{"width": "100%", "padding": "10px", "fontSize": "16px", "border": "1px solid #ccc", "borderRadius": "4px", "minHeight": "120px", "fontFamily": "monospace", "boxSizing": "border-box"}}/>
            </div>
            <div>
                <label style={{"display": "block", "marginBottom": "5px"}}>Instructions</label>
                <textarea value={instructions}
                    onChange={lambda (e: ChangeEvent) { instructions = e.target.value; }}
                    style={{"width": "100%", "padding": "10px", "fontSize": "16px", "border": "1px solid #ccc", "borderRadius": "4px", "minHeight": "150px", "fontFamily": "monospace", "boxSizing": "border-box"}}/>
            </div>
            {error and <p style={{"color": "red"}}>{error}</p>}
            <div style={{"display": "flex", "gap": "10px"}}>
                <button onClick={lambda { save(); }} style={{"padding": "10px 20px", "fontSize": "16px", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Save Recipe</button>
                <Link to="/" style={{"padding": "10px 20px", "fontSize": "16px", "backgroundColor": "#999", "color": "white", "textDecoration": "none", "borderRadius": "4px"}}>Cancel</Link>
            </div>
        </div>
    </div>
}
