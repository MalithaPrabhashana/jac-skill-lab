import from "@jac/runtime" { useNavigate }
import from store { Recipe, add_recipe }

def:pub AddRecipe -> JsxPage {
    has title: str = "",
        ingredients: str = "",
        instructions: str = "",
        error: str = "",
        username: str = "user";

    nav = useNavigate();

    async def addRecipe {
        if not title.strip() {
            error = "Title is required";
            return;
        }
        if not ingredients.strip() {
            error = "Ingredients are required";
            return;
        }
        if not instructions.strip() {
            error = "Instructions are required";
            return;
        }
        
        ing_list: list[str] = [i.strip() for i in ingredients.split("\n") if i.strip()];
        
        result: Recipe | None = None;
        result = await add_recipe(username, title.strip(), ing_list, instructions.strip());
        
        if result is None {
            error = "Failed to add recipe";
            return;
        }
        
        nav("/");
    }

    return <div style={{"fontFamily": "sans-serif", "maxWidth": "600px", "margin": "20px auto"}}>
        <h1>Add a Recipe</h1>
        
        <div style={{"marginBottom": "15px"}}>
            <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>Title</label>
            <input type="text" value={title} placeholder="Recipe title"
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                style={{"width": "100%", "padding": "8px", "boxSizing": "border-box", "borderRadius": "4px", "border": "1px solid #ccc"}}/>
        </div>

        <div style={{"marginBottom": "15px"}}>
            <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>Ingredients (one per line)</label>
            <textarea value={ingredients} placeholder="2 cups flour\n1 egg\n..."
                onChange={lambda (e: ChangeEvent) { ingredients = e.target.value; }}
                style={{"width": "100%", "padding": "8px", "boxSizing": "border-box", "borderRadius": "4px", "border": "1px solid #ccc", "fontFamily": "sans-serif", "minHeight": "120px"}}/>
        </div>

        <div style={{"marginBottom": "15px"}}>
            <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>Instructions</label>
            <textarea value={instructions} placeholder="Step by step instructions..."
                onChange={lambda (e: ChangeEvent) { instructions = e.target.value; }}
                style={{"width": "100%", "padding": "8px", "boxSizing": "border-box", "borderRadius": "4px", "border": "1px solid #ccc", "fontFamily": "sans-serif", "minHeight": "150px"}}/>
        </div>

        {error and <p style={{"color": "red", "marginBottom": "15px"}}>{error}</p>}

        <button onClick={lambda { addRecipe(); }}
            style={{"padding": "10px 20px", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "1em"}}>
            Save Recipe
        </button>
    </div>;
}
