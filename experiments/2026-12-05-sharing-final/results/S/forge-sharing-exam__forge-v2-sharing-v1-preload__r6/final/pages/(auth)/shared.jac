import from "@jac/runtime" { Link }
import from store { shared_with_me, get_shared_recipe, SharedRecipeSummary, Recipe }

def:pub SharedWithMe -> JsxPage {
    has shared_recipes: list[SharedRecipeSummary] = [];
    has viewing_recipe: Recipe | None = None;
    has viewing_id: str = "";

    can with entry {
        load();
    }

    async def load {
        shared_recipes = await shared_with_me();
    }

    async def viewRecipe(recipe_id: str) {
        viewing_id = recipe_id;
        viewing_recipe = await get_shared_recipe(recipe_id);
    }

    async def closeRecipe {
        viewing_recipe = None;
        viewing_id = "";
    }

    <div>
        <h2>Shared with Me</h2>

        {viewing_recipe is None and <div>
            {len(shared_recipes) > 0 and <ul style={{"listStyle": "none", "padding": "0"}}>
                {[
                    <li key={jid(r)} style={{"marginBottom": "10px", "padding": "10px", "border": "1px solid #eee", "borderRadius": "4px"}}>
                        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                            <div>
                                <p style={{"margin": "0 0 5px 0", "fontSize": "16px", "fontWeight": "500"}}>
                                    {r.title}
                                </p>
                                <p style={{"margin": "0", "fontSize": "14px", "color": "#666"}}>
                                    Shared by: {r.shared_by}
                                </p>
                            </div>
                            <button onClick={lambda { viewRecipe(r.id); }} style={{"padding": "5px 10px"}}>View</button>
                        </div>
                    </li>
                    for r in shared_recipes
                ]}
            </ul>}
            {len(shared_recipes) == 0 and <p>No recipes have been shared with you yet.</p>}
        </div>}

        {viewing_recipe is not None and <div style={{"padding": "15px", "border": "2px solid #0066cc", "borderRadius": "8px", "backgroundColor": "#f0f7ff"}}>
            <button onClick={lambda { closeRecipe(); }} style={{"marginBottom": "10px", "padding": "5px 10px"}}>← Back</button>
            <h3>{viewing_recipe.title}</h3>
            <p style={{"fontSize": "14px", "color": "#666", "marginBottom": "15px"}}>
                (Read-only - shared by another user)
            </p>

            <div style={{"marginBottom": "15px"}}>
                <h4>Ingredients</h4>
                <pre style={{"whiteSpace": "pre-wrap", "wordWrap": "break-word", "backgroundColor": "#fff", "padding": "10px", "borderRadius": "4px", "border": "1px solid #ddd"}}>
                    {viewing_recipe.ingredients}
                </pre>
            </div>

            <div>
                <h4>Instructions</h4>
                <pre style={{"whiteSpace": "pre-wrap", "wordWrap": "break-word", "backgroundColor": "#fff", "padding": "10px", "borderRadius": "4px", "border": "1px solid #ddd"}}>
                    {viewing_recipe.instructions}
                </pre>
            </div>
        </div>}
    </div>
}
