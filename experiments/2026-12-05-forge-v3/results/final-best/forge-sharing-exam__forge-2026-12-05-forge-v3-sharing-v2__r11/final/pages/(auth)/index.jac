import from "@jac/runtime" { Link }
import from store { Recipe, list_recipes }

def:pub Home -> JsxPage {
    has recipes: list[Recipe] = [];

    can with entry { load(); }

    async def load {
        recipes = await list_recipes();
    }

    <div>
        <h1>My Recipes</h1>
        {len(recipes) > 0 and <ul style={{"listStyle": "none", "padding": "0"}}>
            {[
                <li key={jid(r)} style={{"marginBottom": "10px", "padding": "10px", "border": "1px solid #ddd", "borderRadius": "4px"}}>
                    <Link to={"/recipe/" + jid(r)} style={{"textDecoration": "none", "color": "#0066cc", "fontSize": "18px", "fontWeight": "bold"}}>
                        {r.title}
                    </Link>
                </li>
                for r in recipes
            ]}
        </ul>}
        {len(recipes) == 0 and <p>No recipes yet. <Link to="/recipe/new">Create one!</Link></p>}
    </div>
}
