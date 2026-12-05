import from "@jac/runtime" { Link }
import from store { Recipe, shared_with_me }

def:pub SharedWithMePage -> JsxPage {
    has recipes: list[Recipe] = [];

    can with entry {
        load();
    }

    async def load {
        recipes = await shared_with_me();
    }

    <div>
        <h1>Recipes Shared With Me</h1>
        {len(recipes) == 0 and <p style={{"color": "#666"}}>No recipes shared with you yet.</p>}
        {len(recipes) > 0 and <ul style={{"listStyle": "none", "padding": "0"}}>
            {[
                <li key={jid(r)} style={{"marginBottom": "15px", "padding": "15px", "border": "1px solid #ddd", "borderRadius": "8px", "backgroundColor": "#f9f9f9"}}>
                    <h3 style={{"margin": "0 0 10px 0"}}>{r.title}</h3>
                    <div style={{"marginBottom": "10px"}}>
                        <strong>Ingredients:</strong>
                        <div style={{"whiteSpace": "pre-wrap", "marginTop": "5px", "color": "#666", "fontSize": "0.9em"}}>
                            {r.ingredients}
                        </div>
                    </div>
                    <div>
                        <strong>Instructions:</strong>
                        <div style={{"whiteSpace": "pre-wrap", "marginTop": "5px", "color": "#666", "fontSize": "0.9em"}}>
                            {r.instructions}
                        </div>
                    </div>
                </li>
                for r in recipes
            ]}
        </ul>}
    </div>
}
