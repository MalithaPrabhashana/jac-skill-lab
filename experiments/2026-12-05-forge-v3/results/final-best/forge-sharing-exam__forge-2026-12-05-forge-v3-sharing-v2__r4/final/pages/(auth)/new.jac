import from "@jac/runtime" { Link, useNavigate }
import from store { add_recipe }

def:pub NewRecipe -> JsxPage {
    has title: str = "",
        ingredients: str = "",
        instructions: str = "",
        error: str = "",
        saved: bool = False;

    nav = useNavigate();

    async def save {
        result = await add_recipe(title, ingredients, instructions);
        if result is None {
            error = "Please fill in all fields";
            return;
        }
        error = "";
        saved = True;
        nav("/");
    }

    <div style={{"maxWidth": "600px", "margin": "20px auto", "fontFamily": "sans-serif", "padding": "0 20px"}}>
        <h1>New Recipe</h1>
        <form style={{"display": "flex", "flexDirection": "column", "gap": "15px"}}>
            <div>
                <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>Title</label>
                <input type="text" placeholder="Recipe title" value={title}
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                    style={{"width": "100%", "padding": "8px", "boxSizing": "border-box"}}/>
            </div>
            <div>
                <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>Ingredients</label>
                <textarea placeholder="One ingredient per line" value={ingredients}
                    onChange={lambda (e: ChangeEvent) { ingredients = e.target.value; }}
                    style={{"width": "100%", "minHeight": "120px", "padding": "8px", "fontFamily": "sans-serif", "boxSizing": "border-box"}}/>
            </div>
            <div>
                <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>Instructions</label>
                <textarea placeholder="Step-by-step instructions" value={instructions}
                    onChange={lambda (e: ChangeEvent) { instructions = e.target.value; }}
                    style={{"width": "100%", "minHeight": "120px", "padding": "8px", "fontFamily": "sans-serif", "boxSizing": "border-box"}}/>
            </div>
            {error and <p style={{"color": "red"}}>{error}</p>}
            <div style={{"display": "flex", "gap": "10px"}}>
                <button type="button" onClick={lambda { save(); }} style={{"flex": "1", "padding": "10px", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Save Recipe</button>
                <Link to="/">
                    <button type="button" style={{"flex": "1", "padding": "10px", "backgroundColor": "#ddd", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Cancel</button>
                </Link>
            </div>
        </form>
    </div>
}
