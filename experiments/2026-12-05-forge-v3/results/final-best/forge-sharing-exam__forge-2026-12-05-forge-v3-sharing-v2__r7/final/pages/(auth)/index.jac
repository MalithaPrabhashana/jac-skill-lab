import from "@jac/runtime" { Link }
import from store { Recipe, list_recipes, add_recipe, get_my_root_id }

def:pub Home -> JsxPage {
    has recipes: list[Recipe] = [],
        title: str = "",
        ingredients: str = "",
        instructions: str = "",
        error: str = "",
        my_root_id: str = "";

    can with entry { load(); }

    async def load {
        recipes = await list_recipes();
        my_root_id = await get_my_root_id();
    }

    async def addRecipe(e: FormEvent) {
        e.preventDefault();
        made: Recipe | None = None;
        made = await add_recipe(title, ingredients, instructions);
        if made is None {
            error = "Failed to add recipe";
            return;
        }
        error = "";
        title = "";
        ingredients = "";
        instructions = "";
        await load();
    }

    <div>
        <h2>Add Recipe</h2>
        <form onSubmit={addRecipe} style={{"marginBottom": "30px", "padding": "15px", "border": "1px solid #ddd", "borderRadius": "8px"}}>
            <div style={{"marginBottom": "10px"}}>
                <label style={{"display": "block", "marginBottom": "5px"}}>Title</label>
                <input placeholder="Recipe title" value={title}
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                    style={{"width": "100%", "padding": "8px", "boxSizing": "border-box"}}/>
            </div>
            <div style={{"marginBottom": "10px"}}>
                <label style={{"display": "block", "marginBottom": "5px"}}>Ingredients</label>
                <textarea placeholder="One ingredient per line" value={ingredients}
                    onChange={lambda (e: ChangeEvent) { ingredients = e.target.value; }}
                    style={{"width": "100%", "padding": "8px", "boxSizing": "border-box", "minHeight": "100px"}}/>
            </div>
            <div style={{"marginBottom": "10px"}}>
                <label style={{"display": "block", "marginBottom": "5px"}}>Instructions</label>
                <textarea placeholder="Step by step instructions" value={instructions}
                    onChange={lambda (e: ChangeEvent) { instructions = e.target.value; }}
                    style={{"width": "100%", "padding": "8px", "boxSizing": "border-box", "minHeight": "100px"}}/>
            </div>
            <button type="submit" style={{"padding": "10px 20px", "backgroundColor": "#28a745", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                Add Recipe
            </button>
        </form>
        {error and <p style={{"color": "red"}}>{error}</p>}

        <h2>My Recipes</h2>
        {len(recipes) == 0 and <p>No recipes yet. Add one above!</p>}
        <ul style={{"listStyle": "none", "padding": "0"}}>
            {[
                <li key={jid(r)} style={{"marginBottom": "10px", "padding": "10px", "border": "1px solid #ddd", "borderRadius": "4px"}}>
                    <Link to={"/recipe/" + jid(r)} style={{"textDecoration": "none", "color": "#0066cc", "fontWeight": "bold"}}>
                        {r.title}
                    </Link>
                    {r.owner_id != my_root_id and <span style={{"marginLeft": "10px", "color": "#666", "fontSize": "12px"}}>(shared)</span>}
                </li>
                for r in recipes
            ]}
        </ul>
    </div>
}
