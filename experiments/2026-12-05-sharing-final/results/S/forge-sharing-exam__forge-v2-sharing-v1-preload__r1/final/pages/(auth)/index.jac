import from "@jac/runtime" { Link }
import from store { Recipe, list_my_recipes, add_recipe }

def:pub Home -> JsxPage {
    has recipes: list[Recipe] = [],
        title: str = "",
        error: str = "";

    can with entry { load(); }

    async def load {
        recipes = await list_my_recipes();
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        if not title.strip() {
            error = "Title is required";
            return;
        }
        made: Recipe | None = None;
        made = await add_recipe(title, [], "");
        if made is None {
            error = "Failed to add recipe";
            return;
        }
        error = "";
        title = "";
        await load();
    }

    <div>
        <h1>My Recipes</h1>
        <form onSubmit={add} style={{"marginBottom": "20px"}}>
            <div style={{"display": "flex", "gap": "10px"}}>
                <input placeholder="Recipe title" value={title}
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                    style={{"flex": "1", "padding": "8px"}}/>
                <button type="submit" style={{"padding": "8px 16px", "cursor": "pointer"}}>Add Recipe</button>
            </div>
        </form>
        {error and <p style={{"color": "red"}}>{error}</p>}

        {len(recipes) == 0 and <p>No recipes yet. Add one to get started!</p>}

        <ul style={{"listStyle": "none", "padding": "0"}}>
            {[
                <li key={jid(r)} style={{"marginBottom": "10px", "padding": "10px", "border": "1px solid #ddd", "borderRadius": "4px"}}>
                    <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                        <Link to={"/recipes/" + jid(r)} style={{"textDecoration": "none", "color": "#0066cc"}}>
                            {r.title}
                        </Link>
                    </div>
                </li>
                for r in recipes
            ]}
        </ul>
    </div>
}
