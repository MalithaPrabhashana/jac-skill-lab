import from "@jac/runtime" { Link, useNavigate }
import from store { Recipe, list_recipes, delete_recipe }

def:pub Home -> JsxPage {
    has recipes: list[Recipe] = [];

    nav = useNavigate();

    can with entry { load(); }

    async def load {
        recipes = await list_recipes();
    }

    async def remove_recipe(recipe_id: str) {
        ok: bool = False;
        ok = await delete_recipe(recipe_id);
        if ok { await load(); }
    }

    <div style={{"padding": "2rem"}}>
        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center", "marginBottom": "2rem"}}>
            <h1>My Recipes</h1>
            <button onClick={lambda { nav("/recipes/new"); }} style={{"padding": "0.5rem 1rem"}}>New Recipe</button>
        </div>

        {len(recipes) == 0 and <p>No recipes yet. <Link to="/recipes/new">Create one</Link></p>}

        {len(recipes) > 0 and <ul style={{"listStyle": "none", "padding": "0"}}>
            {[
                <li key={jid(r)} style={{"padding": "1rem", "border": "1px solid #ddd", "marginBottom": "0.5rem", "borderRadius": "0.25rem"}}>
                    <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                        <div>
                            <Link to={"/recipes/" + jid(r)} style={{"fontSize": "1.1rem", "fontWeight": "bold", "textDecoration": "none", "color": "#0066cc"}}>{r.title}</Link>
                            <p style={{"margin": "0.5rem 0 0 0", "fontSize": "0.9rem", "color": "#666"}}>{r.ingredients.split("\n")[0] if r.ingredients else ""}</p>
                        </div>
                        <button onClick={lambda { remove_recipe(jid(r)); }} style={{"backgroundColor": "#dc3545", "color": "white", "border": "none", "padding": "0.5rem 1rem", "borderRadius": "0.25rem", "cursor": "pointer"}}>Delete</button>
                    </div>
                </li>
                for r in recipes
            ]}
        </ul>}
    </div>
}
