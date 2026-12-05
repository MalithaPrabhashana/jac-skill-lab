import from "@jac/runtime" { Link, useNavigate }
import from store { Recipe, list_recipes, add_recipe, remove_recipe, list_shared }

def:pub HomePage -> JsxPage {
    has recipes: list[Recipe] = [],
        shared: list[dict[str, any]] = [],
        title: str = "",
        ingredients: str = "",
        instructions: str = "",
        error: str = "";

    nav = useNavigate();

    can with entry { load(); }

    async def load {
        recipes = await list_recipes();
        shared = await list_shared();
    }

    async def addRecipe(e: FormEvent) {
        e.preventDefault();
        if not title.strip() {
            error = "Title is required";
            return;
        }
        ing_list: list[str] = [i.strip() for i in ingredients.split(",") if i.strip()];
        if len(ing_list) == 0 {
            error = "Add at least one ingredient";
            return;
        }
        if not instructions.strip() {
            error = "Instructions are required";
            return;
        }
        made: Recipe | None = None;
        made = await add_recipe(title, ing_list, instructions);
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

    async def deleteRecipe(id: str) {
        ok: bool = False;
        ok = await remove_recipe(id);
        if ok { await load(); }
    }

    <div>
        <h1>Recipe Box</h1>

        <section style={{"marginBottom": "30px"}}>
            <h2>Add a Recipe</h2>
            <form onSubmit={addRecipe} style={{"display": "flex", "flexDirection": "column", "gap": "10px"}}>
                <input placeholder="Recipe title" value={title}
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                    style={{"padding": "8px", "borderRadius": "4px", "border": "1px solid #ccc"}}/>
                <textarea placeholder="Ingredients (comma-separated)" value={ingredients}
                    onChange={lambda (e: ChangeEvent) { ingredients = e.target.value; }}
                    style={{"padding": "8px", "borderRadius": "4px", "border": "1px solid #ccc", "minHeight": "60px", "fontFamily": "system-ui"}}/>
                <textarea placeholder="Instructions" value={instructions}
                    onChange={lambda (e: ChangeEvent) { instructions = e.target.value; }}
                    style={{"padding": "8px", "borderRadius": "4px", "border": "1px solid #ccc", "minHeight": "100px", "fontFamily": "system-ui"}}/>
                <button type="submit" style={{"padding": "10px", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                    Save Recipe
                </button>
            </form>
            {error and <p style={{"color": "#ff6b6b"}}>{error}</p>}
        </section>

        <section style={{"marginBottom": "30px"}}>
            <h2>My Recipes</h2>
            {len(recipes) == 0 and <p style={{"color": "#666"}}>No recipes yet. Add one above!</p>}
            <ul style={{"listStyle": "none", "padding": "0"}}>
                {[
                    <li key={jid(r)} style={{"marginBottom": "10px", "padding": "10px", "backgroundColor": "#f5f5f5", "borderRadius": "4px", "display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                        <Link to={"/recipe/" + jid(r)} style={{"textDecoration": "none", "color": "#0066cc", "flex": "1"}}>
                            {r.title}
                        </Link>
                        <button onClick={lambda { deleteRecipe(jid(r)); }}
                            style={{"padding": "6px 12px", "backgroundColor": "#ff6b6b", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                            Delete
                        </button>
                    </li>
                    for r in recipes
                ]}
            </ul>
        </section>

        <section>
            <h2>Shared with Me</h2>
            {len(shared) == 0 and <p style={{"color": "#666"}}>No recipes shared with you yet.</p>}
            <ul style={{"listStyle": "none", "padding": "0"}}>
                {[
                    <li key={s["id"]} style={{"marginBottom": "10px", "padding": "10px", "backgroundColor": "#f9f9f9", "borderRadius": "4px"}}>
                        <Link to={"/recipe/" + s["id"]} style={{"textDecoration": "none", "color": "#0066cc"}}>
                            {s["title"]} <span style={{"color": "#666", "fontSize": "0.9em"}}>by {s["owner"]}</span>
                        </Link>
                    </li>
                    for s in shared
                ]}
            </ul>
        </section>
    </div>
}
