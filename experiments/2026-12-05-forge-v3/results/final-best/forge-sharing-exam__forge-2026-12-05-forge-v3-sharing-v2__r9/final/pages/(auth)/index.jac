import from "@jac/runtime" { Link }
import from store { add_recipe, list_recipes, delete_recipe }

def:pub Home -> JsxPage {
    has recipes: list[dict[str, str]] = [];
    has title: str = "";
    has ingredients: str = "";
    has instructions: str = "";
    has error: str = "";
    has success: str = "";

    can with entry { load(); }

    async def load {
        all_recipes = await list_recipes();
        recipes = [{
            "id": jid(r),
            "title": r.title,
            "ingredients": r.ingredients,
            "instructions": r.instructions
        } for r in all_recipes];
        success = "";
    }

    async def addRecipe(e: FormEvent) {
        e.preventDefault();
        made = await add_recipe(title, ingredients, instructions);
        if made is None {
            error = "Please fill in all fields";
            return;
        }
        error = "";
        title = "";
        ingredients = "";
        instructions = "";
        success = "Recipe added!";
        await load();
    }

    async def remove(id: str) {
        await delete_recipe(id);
        await load();
    }

    <div>
        <h1 style={{"marginBottom": "2rem"}}>📖 My Recipes</h1>

        <form onSubmit={addRecipe} style={{"marginBottom": "2rem", "padding": "1.5rem", "backgroundColor": "#f9f9f9", "borderRadius": "8px", "border": "1px solid #eee"}}>
            <h2 style={{"fontSize": "1.25rem", "marginBottom": "1rem"}}>Add New Recipe</h2>

            <div style={{"marginBottom": "1rem"}}>
                <label style={{"display": "block", "marginBottom": "0.5rem", "fontWeight": "bold"}}>Title</label>
                <input placeholder="Recipe title" value={title}
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                    style={{"width": "100%", "padding": "0.5rem", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box"}}/>
            </div>

            <div style={{"marginBottom": "1rem"}}>
                <label style={{"display": "block", "marginBottom": "0.5rem", "fontWeight": "bold"}}>Ingredients</label>
                <textarea placeholder="One ingredient per line" value={ingredients}
                    onChange={lambda (e: ChangeEvent) { ingredients = e.target.value; }}
                    style={{"width": "100%", "padding": "0.5rem", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box", "minHeight": "80px", "fontFamily": "system-ui"}}/>
            </div>

            <div style={{"marginBottom": "1rem"}}>
                <label style={{"display": "block", "marginBottom": "0.5rem", "fontWeight": "bold"}}>Instructions</label>
                <textarea placeholder="Step-by-step instructions" value={instructions}
                    onChange={lambda (e: ChangeEvent) { instructions = e.target.value; }}
                    style={{"width": "100%", "padding": "0.5rem", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box", "minHeight": "100px", "fontFamily": "system-ui"}}/>
            </div>

            {error and <p style={{"color": "#dc3545", "marginBottom": "1rem"}}>{error}</p>}
            {success and <p style={{"color": "#28a745", "marginBottom": "1rem"}}>{success}</p>}

            <button type="submit" style={{"padding": "0.75rem 1.5rem", "backgroundColor": "#007bff", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}>Add Recipe</button>
        </form>

        <h2 style={{"marginBottom": "1rem"}}>Your Recipes</h2>
        {len(recipes) == 0 and <p style={{"color": "#666"}}>No recipes yet. Add one above!</p>}

        <ul style={{"listStyle": "none", "padding": "0"}}>
            {[
                <li key={r["id"]} style={{"padding": "1rem", "border": "1px solid #ddd", "borderRadius": "4px", "marginBottom": "1rem", "backgroundColor": "#fff"}}>
                    <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start"}}>
                        <div style={{"flex": "1"}}>
                            <Link to={"/recipes/" + r["id"]} style={{"fontSize": "1.1rem", "fontWeight": "bold", "color": "#007bff", "textDecoration": "none"}}>
                                {r["title"]}
                            </Link>
                            <p style={{"margin": "0.5rem 0", "color": "#666", "fontSize": "0.9rem"}}>
                                {len(r["ingredients"].split(chr(10)))} ingredients
                            </p>
                        </div>
                        <button onClick={lambda { remove(r["id"]); }} style={{"padding": "0.5rem 1rem", "backgroundColor": "#dc3545", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Delete</button>
                    </div>
                </li>
                for r in recipes
            ]}
        </ul>
    </div>
}
