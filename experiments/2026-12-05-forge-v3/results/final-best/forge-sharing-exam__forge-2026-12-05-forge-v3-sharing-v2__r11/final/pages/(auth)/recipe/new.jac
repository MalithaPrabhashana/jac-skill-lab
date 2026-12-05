import from "@jac/runtime" { useNavigate, Link }
import from store { add_recipe }

def:pub NewRecipe -> JsxPage {
    has title: str = "",
        ingredients: str = "",
        instructions: str = "",
        error: str = "";

    nav = useNavigate();

    async def save(e: FormEvent) {
        e.preventDefault();
        if not title.strip() or not ingredients.strip() or not instructions.strip() {
            error = "All fields are required";
            return;
        }
        made = await add_recipe(title, ingredients, instructions);
        if made is None {
            error = "Failed to create recipe";
            return;
        }
        nav("/");
    }

    <div>
        <h1>New Recipe</h1>
        <form onSubmit={save}>
            <div style={{"marginBottom": "15px"}}>
                <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>Title</label>
                <input type="text" value={title}
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                    placeholder="Recipe title"
                    style={{"width": "100%", "padding": "8px", "boxSizing": "border-box"}}/>
            </div>
            <div style={{"marginBottom": "15px"}}>
                <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>Ingredients</label>
                <textarea value={ingredients}
                    onChange={lambda (e: ChangeEvent) { ingredients = e.target.value; }}
                    placeholder="One per line"
                    rows={5}
                    style={{"width": "100%", "padding": "8px", "boxSizing": "border-box", "fontFamily": "monospace"}}/>
            </div>
            <div style={{"marginBottom": "15px"}}>
                <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>Instructions</label>
                <textarea value={instructions}
                    onChange={lambda (e: ChangeEvent) { instructions = e.target.value; }}
                    placeholder="Step by step"
                    rows={5}
                    style={{"width": "100%", "padding": "8px", "boxSizing": "border-box", "fontFamily": "monospace"}}/>
            </div>
            {error and <p style={{"color": "red"}}>{error}</p>}
            <div style={{"display": "flex", "gap": "10px"}}>
                <button type="submit" style={{"flex": "1", "padding": "10px", "cursor": "pointer"}}>Save</button>
                <Link to="/" style={{"flex": "1", "padding": "10px", "textAlign": "center", "border": "1px solid #ccc", "borderRadius": "4px", "textDecoration": "none", "cursor": "pointer"}}>Cancel</Link>
            </div>
        </form>
    </div>
}
