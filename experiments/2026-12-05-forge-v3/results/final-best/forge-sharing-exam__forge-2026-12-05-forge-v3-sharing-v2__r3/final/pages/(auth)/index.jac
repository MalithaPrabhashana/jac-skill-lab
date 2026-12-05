import from "@jac/runtime" { Link, useNavigate }
import from store { list_recipes, shared_with_me, Recipe }

def:pub HomePage -> JsxPage {
    has recipes: list[Recipe] = [],
        shared_recipes: list[tuple[Recipe, str]] = [];

    can with entry { load(); }

    async def load {
        recipes = await list_recipes();
        shared_recipes = await shared_with_me();
    }

    <div>
        <div style={{"marginBottom": "30px"}}>
            <h2>My Recipes</h2>
            <Link to="/recipe/new" style={{"display": "inline-block", "padding": "10px 20px", "backgroundColor": "#4CAF50", "color": "white", "textDecoration": "none", "borderRadius": "4px"}}>Add New Recipe</Link>
            {recipes and <ul style={{"listStyle": "none", "padding": "0", "marginTop": "15px"}}>
                {[
                    <li key={jid(r)} style={{"padding": "10px", "borderBottom": "1px solid #ddd"}}>
                        <Link to={"/recipe/" + jid(r)} style={{"textDecoration": "none", "color": "#2196F3", "fontWeight": "bold"}}>{r.title}</Link>
                    </li>
                    for r in recipes
                ]}
            </ul>}
            {len(recipes) == 0 and <p>No recipes yet. <Link to="/recipe/new">Create one!</Link></p>}
        </div>

        <div style={{"marginBottom": "30px"}}>
            <h2>Recipes Shared With Me</h2>
            {shared_recipes and <ul style={{"listStyle": "none", "padding": "0"}}>
                {[
                    <li key={jid(r[0])} style={{"padding": "10px", "borderBottom": "1px solid #ddd"}}>
                        <strong>{r[0].title}</strong> (from {r[1]})
                        <div style={{"fontSize": "14px", "color": "#666", "marginTop": "5px"}}>
                            {r[0].ingredients[:100]}...
                        </div>
                    </li>
                    for r in shared_recipes
                ]}
            </ul>}
            {len(shared_recipes) == 0 and <p>No recipes shared with you yet.</p>}
        </div>
    </div>
}
