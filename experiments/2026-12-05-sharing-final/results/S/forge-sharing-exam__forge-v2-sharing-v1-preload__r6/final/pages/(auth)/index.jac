import from "@jac/runtime" { Link }
import from store { add_recipe, list_recipes, delete_recipe, Recipe }

def:pub MyRecipes -> JsxPage {
    has recipes: list[Recipe] = [];
    has title: str = "";
    has ingredients: str = "";
    has instructions: str = "";
    has error: str = "";
    has success: str = "";

    can with entry {
        load();
    }

    async def load {
        recipes = await list_recipes();
        success = "";
    }

    async def addRecipe(e: FormEvent) {
        e.preventDefault();
        if not title.strip() or not ingredients.strip() or not instructions.strip() {
            error = "All fields required";
            return;
        }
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
        success = "Recipe added!";
        await load();
    }

    async def remove(id: str) {
        ok: bool = False;
        ok = await delete_recipe(id);
        if ok {
            await load();
        }
    }

    <div>
        <h2>My Recipes</h2>
        <form onSubmit={addRecipe} style={{"marginBottom": "30px", "padding": "15px", "border": "1px solid #ddd", "borderRadius": "8px"}}>
            <h3>Add New Recipe</h3>
            <div style={{"marginBottom": "10px"}}>
                <input placeholder="Recipe Title" value={title}
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                    style={{"width": "100%", "padding": "8px", "boxSizing": "border-box"}}/>
            </div>
            <div style={{"marginBottom": "10px"}}>
                <textarea placeholder="Ingredients (one per line)" value={ingredients}
                    onChange={lambda (e: ChangeEvent) { ingredients = e.target.value; }}
                    style={{"width": "100%", "padding": "8px", "boxSizing": "border-box", "minHeight": "80px"}}/>
            </div>
            <div style={{"marginBottom": "10px"}}>
                <textarea placeholder="Instructions" value={instructions}
                    onChange={lambda (e: ChangeEvent) { instructions = e.target.value; }}
                    style={{"width": "100%", "padding": "8px", "boxSizing": "border-box", "minHeight": "80px"}}/>
            </div>
            {error and <p style={{"color": "red"}}>{error}</p>}
            {success and <p style={{"color": "green"}}>{success}</p>}
            <button type="submit" style={{"padding": "10px 15px"}}>Add Recipe</button>
        </form>

        {len(recipes) > 0 and <div>
            <h3>Your Recipes</h3>
            <ul style={{"listStyle": "none", "padding": "0"}}>
                {[
                    <li key={jid(r)} style={{"marginBottom": "10px", "padding": "10px", "border": "1px solid #eee", "borderRadius": "4px"}}>
                        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                            <Link to={"/recipe/" + jid(r)} style={{"textDecoration": "none", "color": "inherit", "fontSize": "16px", "fontWeight": "500"}}>
                                {r.title}
                            </Link>
                            <div style={{"display": "flex", "gap": "10px"}}>
                                <button onClick={lambda { remove(jid(r)); }} style={{"padding": "5px 10px"}}>Delete</button>
                            </div>
                        </div>
                    </li>
                    for r in recipes
                ]}
            </ul>
        </div>}
        {len(recipes) == 0 and <p>No recipes yet. Add your first recipe above!</p>}
    </div>
}
