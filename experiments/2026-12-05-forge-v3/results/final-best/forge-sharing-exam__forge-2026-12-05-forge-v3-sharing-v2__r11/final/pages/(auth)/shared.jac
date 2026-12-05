import from "@jac/runtime" { Link }
import from store { Recipe, get_shared_recipes, get_recipe_owner }

def:pub SharedRecipes -> JsxPage {
    has recipes: list[Recipe] = [],
        recipeOwners: dict[str, str] = {};

    can with entry { load(); }

    async def load {
        recipes = await get_shared_recipes();
        recipeOwners = {};
        for r in recipes {
            owner: str | None = None;
            owner = await get_recipe_owner(jid(r));
            if owner is not None {
                recipeOwners[jid(r)] = owner;
            }
        }
    }

    <div>
        <h1>Recipes Shared with Me</h1>
        {len(recipes) > 0 and <ul style={{"listStyle": "none", "padding": "0"}}>
            {[
                <li key={jid(r)} style={{"marginBottom": "15px", "padding": "15px", "border": "1px solid #ddd", "borderRadius": "4px", "backgroundColor": "#f9f9f9"}}>
                    <Link to={"/recipe/" + jid(r)} style={{"textDecoration": "none", "color": "#0066cc", "fontSize": "18px", "fontWeight": "bold"}}>
                        {r.title}
                    </Link>
                    <div style={{"marginTop": "5px", "fontSize": "14px", "color": "#666"}}>
                        from {recipeOwners.get(jid(r), "Unknown")}
                    </div>
                </li>
                for r in recipes
            ]}
        </ul>}
        {len(recipes) == 0 and <p>No recipes have been shared with you yet.</p>}
    </div>
}
