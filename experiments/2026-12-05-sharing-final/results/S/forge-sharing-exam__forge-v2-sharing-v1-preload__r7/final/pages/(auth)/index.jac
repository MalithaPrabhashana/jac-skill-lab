import from "@jac/runtime" { Link }
import from store { Recipe, list_recipes }

def:pub HomePage -> JsxPage {
    has recipes: list[Recipe] = [];

    can with entry {
        load();
    }

    async def load {
        recipes = await list_recipes();
    }

    <div>
        <h1>My Recipes</h1>
        {len(recipes) == 0 and <p style={{"color": "#666"}}>No recipes yet. <Link to="/recipe/new" style={{"color": "#0066cc"}}>Create one!</Link></p>}
        {len(recipes) > 0 and <ul style={{"listStyle": "none", "padding": "0"}}>
            {[
                <li key={jid(r)} style={{"marginBottom": "15px", "padding": "15px", "border": "1px solid #ddd", "borderRadius": "8px"}}>
                    <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                        <h3 style={{"margin": "0", "marginBottom": "10px"}}><Link to={"/recipe/" + jid(r)} style={{"textDecoration": "none", "color": "#0066cc"}}>{r.title}</Link></h3>
                        <span style={{"fontSize": "0.9em", "color": "#666"}}>Ingredients: {len(r.ingredients.split(","))}</span>
                    </div>
                </li>
                for r in recipes
            ]}
        </ul>}
    </div>
}
