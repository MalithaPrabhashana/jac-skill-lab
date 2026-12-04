import from "@jac/runtime" { useNavigate }
import from store { add_recipe }

def:pub CreateRecipe -> JsxPage {
    has title: str = "",
        ingredients: str = "",
        instructions: str = "",
        error: str = "";

    nav = useNavigate();

    async def save(e: FormEvent) {
        e.preventDefault();
        if not title.strip() { error = "Title is required"; return; }
        if not ingredients.strip() { error = "Ingredients are required"; return; }
        if not instructions.strip() { error = "Instructions are required"; return; }

        result = await add_recipe(title, ingredients, instructions);
        if result is None {
            error = "Failed to save recipe";
            return;
        }
        nav("/");
    }

    <div style={{"maxWidth": "600px", "margin": "0 auto"}}>
        <h1>New Recipe</h1>

        <form onSubmit={save}>
            <div style={{"marginBottom": "15px"}}>
                <label>Title</label>
                <input placeholder="Recipe name" value={title}
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                    style={{"width": "100%", "padding": "8px", "fontSize": "14px", "boxSizing": "border-box"}}/>
            </div>

            <div style={{"marginBottom": "15px"}}>
                <label>Ingredients (one per line)</label>
                <textarea placeholder="1 cup flour\n2 eggs\n..." value={ingredients}
                    onChange={lambda (e: ChangeEvent) { ingredients = e.target.value; }}
                    style={{"width": "100%", "padding": "8px", "fontSize": "14px", "minHeight": "120px", "boxSizing": "border-box"}}/>
            </div>

            <div style={{"marginBottom": "15px"}}>
                <label>Instructions</label>
                <textarea placeholder="1. Mix ingredients\n2. ..." value={instructions}
                    onChange={lambda (e: ChangeEvent) { instructions = e.target.value; }}
                    style={{"width": "100%", "padding": "8px", "fontSize": "14px", "minHeight": "120px", "boxSizing": "border-box"}}/>
            </div>

            {error and <p style={{"color": "red"}}>{error}</p>}

            <button type="submit" style={{"padding": "10px 20px", "cursor": "pointer"}}>Save Recipe</button>
        </form>
    </div>
}
