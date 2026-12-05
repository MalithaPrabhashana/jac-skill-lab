import from "@jac/runtime" { Link, useNavigate }
import from store { Recipe, add_recipe }

def:pub NewRecipe -> JsxPage {
    has title: str = "",
        ingredients: str = "",
        instructions: str = "",
        error: str = "";

    nav = useNavigate();

    async def save(e: FormEvent) {
        e.preventDefault();
        error = "";

        if not title.strip() or not ingredients.strip() or not instructions.strip() {
            error = "All fields are required";
            return;
        }

        recipe: Recipe | None = None;
        recipe = await add_recipe(title, ingredients, instructions);

        if recipe is None {
            error = "Failed to create recipe";
            return;
        }

        nav("/");
    }

    <div style={{"maxWidth": "600px", "margin": "2rem auto", "padding": "2rem"}}>
        <Link to="/" style={{"textDecoration": "none", "color": "#0066cc"}}>&lt; Back</Link>
        <h1>New Recipe</h1>

        <form onSubmit={save}>
            <div style={{"marginBottom": "1.5rem"}}>
                <label style={{"display": "block", "marginBottom": "0.5rem", "fontWeight": "bold"}}>Title</label>
                <input type="text" placeholder="Recipe title" value={title}
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                    style={{"width": "100%", "padding": "0.5rem", "border": "1px solid #ddd", "borderRadius": "0.25rem", "boxSizing": "border-box"}}/>
            </div>

            <div style={{"marginBottom": "1.5rem"}}>
                <label style={{"display": "block", "marginBottom": "0.5rem", "fontWeight": "bold"}}>Ingredients</label>
                <textarea placeholder="One ingredient per line" value={ingredients}
                    onChange={lambda (e: ChangeEvent) { ingredients = e.target.value; }}
                    style={{"width": "100%", "padding": "0.5rem", "border": "1px solid #ddd", "borderRadius": "0.25rem", "minHeight": "150px", "fontFamily": "monospace", "boxSizing": "border-box"}}></textarea>
            </div>

            <div style={{"marginBottom": "1.5rem"}}>
                <label style={{"display": "block", "marginBottom": "0.5rem", "fontWeight": "bold"}}>Instructions</label>
                <textarea placeholder="Step-by-step instructions" value={instructions}
                    onChange={lambda (e: ChangeEvent) { instructions = e.target.value; }}
                    style={{"width": "100%", "padding": "0.5rem", "border": "1px solid #ddd", "borderRadius": "0.25rem", "minHeight": "150px", "fontFamily": "monospace", "boxSizing": "border-box"}}></textarea>
            </div>

            {error and <p style={{"color": "red", "marginBottom": "1rem"}}>{error}</p>}

            <div style={{"display": "flex", "gap": "1rem"}}>
                <button type="submit" style={{"padding": "0.5rem 1.5rem", "backgroundColor": "#28a745", "color": "white", "border": "none", "borderRadius": "0.25rem", "cursor": "pointer"}}>Save Recipe</button>
                <Link to="/" style={{"padding": "0.5rem 1.5rem", "border": "1px solid #ddd", "textDecoration": "none", "color": "#666", "borderRadius": "0.25rem"}}>Cancel</Link>
            </div>
        </form>
    </div>
}
