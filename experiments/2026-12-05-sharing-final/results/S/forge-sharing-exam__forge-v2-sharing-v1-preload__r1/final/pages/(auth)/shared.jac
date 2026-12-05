import from "@jac/runtime" { Link }
import from store { shared_with_me, get_shared_recipe }

def:pub SharedPage -> JsxPage {
    has shared_recipes: list[dict[str, str]] = [],
        recipe_details: dict[str, any] = {};

    can with entry { load(); }

    async def load {
        shared_recipes = await shared_with_me();
    }

    async def viewRecipe(recipe_id: str) {
        rec: any = None;
        rec = await get_shared_recipe(recipe_id);
        if rec is not None {
            recipe_details[recipe_id] = rec;
        }
    }

    <div>
        <h1>Recipes Shared with Me</h1>

        {len(shared_recipes) == 0 and <p>No recipes have been shared with you yet.</p>}

        <ul style={{"listStyle": "none", "padding": "0"}}>
            {[
                <li key={r["id"]} style={{"marginBottom": "15px", "padding": "15px", "border": "1px solid #ddd", "borderRadius": "4px", "background": "#f9f9f9"}}>
                    <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start"}}>
                        <div>
                            <h3 style={{"margin": "0 0 5px 0"}}>{r["title"]}</h3>
                            <p style={{"margin": "0", "color": "#666", "fontSize": "14px"}}>Shared by {r["owner"]}</p>
                        </div>
                        <button onClick={lambda { viewRecipe(r["id"]); }} style={{"padding": "6px 12px", "cursor": "pointer"}}>View</button>
                    </div>

                    {r["id"] in recipe_details and <div style={{"marginTop": "10px", "paddingTop": "10px", "borderTop": "1px solid #ddd"}}>
                        <div style={{"display": "grid", "gridTemplateColumns": "1fr 1fr", "gap": "20px"}}>
                            <div>
                                <h4>Ingredients</h4>
                                <ul style={{"marginTop": "8px", "paddingLeft": "20px"}}>
                                    {[
                                        <li key={ing}>{ing}</li>
                                        for ing in recipe_details[r["id"]].ingredients
                                    ]}
                                </ul>
                            </div>
                            <div>
                                <h4>Instructions</h4>
                                <p style={{"whiteSpace": "preWrap", "marginTop": "8px"}}>{recipe_details[r["id"]].instructions}</p>
                            </div>
                        </div>
                    </div>}
                </li>
                for r in shared_recipes
            ]}
        </ul>
    </div>
}
