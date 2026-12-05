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
        {len(recipes) == 0 and <p>No recipes yet. <Link to="/create">Create one</Link></p>}

        <ul style={{"listStyle": "none", "padding": "0"}}>
            {[
                <li key={jid(r)} style={{"marginBottom": "15px", "padding": "15px", "border": "1px solid #ddd", "borderRadius": "5px"}}>
                    <h2 style={{"margin": "0 0 10px 0"}}>{r.title}</h2>
                    <p style={{"margin": "0 0 10px 0", "color": "#666", "fontSize": "14px"}}>
                        {str(len(r.ingredients.split("\n")))} ingredients
                    </p>
                    <Link to={"/recipe/" + jid(r)} style={{"color": "#0066cc", "textDecoration": "none"}}>View & Share</Link>
                </li>
                for r in recipes
            ]}
        </ul>
    </div>
}
