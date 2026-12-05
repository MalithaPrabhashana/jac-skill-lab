import from "@jac/runtime" { Link }
import from store { Recipe, add_recipe, list_recipes, shared_with_me }

def:pub HomePage -> JsxPage {
    has recipes: list[Recipe] = [],
        shared: list[Recipe] = [],
        showForm: bool = False,
        title: str = "",
        ingredients: str = "",
        instructions: str = "",
        error: str = "";

    can with entry { load(); }

    async def load {
        recipes = await list_recipes();
        shared = await shared_with_me();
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
        showForm = False;
        await load();
    }

    <div style={{"padding": "2rem"}}>
        <h1>My Recipes</h1>

        {not showForm and <button onClick={lambda { showForm = True; }}>+ New Recipe</button>}

        {showForm and <form onSubmit={addRecipe} style={{"marginBottom": "2rem", "padding": "1rem", "border": "1px solid #ccc"}}>
            <div>
                <input placeholder="Recipe title" value={title}
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                    style={{"width": "100%", "marginBottom": "0.5rem", "padding": "0.5rem"}}/>
            </div>
            <div>
                <textarea placeholder="Ingredients (one per line or comma separated)" value={ingredients}
                    onChange={lambda (e: ChangeEvent) { ingredients = e.target.value; }}
                    style={{"width": "100%", "height": "80px", "marginBottom": "0.5rem", "padding": "0.5rem"}}/>
            </div>
            <div>
                <textarea placeholder="Instructions" value={instructions}
                    onChange={lambda (e: ChangeEvent) { instructions = e.target.value; }}
                    style={{"width": "100%", "height": "120px", "marginBottom": "0.5rem", "padding": "0.5rem"}}/>
            </div>
            <div>
                <button type="submit" style={{"marginRight": "0.5rem"}}>Save Recipe</button>
                <button type="button" onClick={lambda { showForm = False; }}>Cancel</button>
            </div>
            {error and <p style={{"color": "red"}}>{error}</p>}
        </form>}

        <h2>Your Recipes ({len(recipes)})</h2>
        {len(recipes) == 0 and <p>No recipes yet. Create one!</p>}
        <ul style={{"listStyle": "none", "padding": "0"}}>
            {[
                <li key={jid(r)} style={{"marginBottom": "1rem", "padding": "1rem", "border": "1px solid #ddd", "borderRadius": "4px"}}>
                    <h3><Link to={"/recipe/" + jid(r)}>{r.title}</Link></h3>
                </li>
                for r in recipes
            ]}
        </ul>

        {len(shared) > 0 and <div style={{"marginTop": "2rem"}}>
            <h2>Shared With Me ({len(shared)})</h2>
            <ul style={{"listStyle": "none", "padding": "0"}}>
                {[
                    <li key={jid(s)} style={{"marginBottom": "1rem", "padding": "1rem", "border": "1px solid #e0e0ff", "borderRadius": "4px", "backgroundColor": "#f5f5ff"}}>
                        <h3><Link to={"/recipe/" + jid(s)}>{s.title}</Link></h3>
                        <p style={{"fontSize": "0.9rem", "color": "#666"}}>Shared by another user</p>
                    </li>
                    for s in shared
                ]}
            </ul>
        </div>}
    </div>
}
