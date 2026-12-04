import from "@jac/runtime" { Link }
import from store { Recipe, shared_with_me }

def:pub Shared -> JsxPage {
    has recipes: list[Recipe] = [];

    can with entry { load(); }

    async def load {
        recipes = await shared_with_me();
    }

    <div>
        <h1>Recipes Shared With Me</h1>

        {len(recipes) == 0 and <p>No recipes have been shared with you yet.</p>}

        <ul style={{listStyle: "none", padding: "0"}}>
            {[
                <li key={jid(r)} style={{border: "1px solid #eee", padding: "15px", marginBottom: "10px", borderRadius: "4px"}}>
                    <h3 style={{margin: "0 0 10px 0"}}>{r.title}</h3>
                    <div style={{marginBottom: "15px"}}>
                        <h4 style={{margin: "10px 0 5px 0"}}>Ingredients:</h4>
                        <pre style={{background: "#f5f5f5", padding: "10px", borderRadius: "4px", whiteSpace: "pre-wrap", wordWrap: "break-word", fontSize: "0.9em"}}>{r.ingredients}</pre>
                    </div>
                    <div>
                        <h4 style={{margin: "10px 0 5px 0"}}>Instructions:</h4>
                        <pre style={{background: "#f5f5f5", padding: "10px", borderRadius: "4px", whiteSpace: "pre-wrap", wordWrap: "break-word", fontSize: "0.9em"}}>{r.instructions}</pre>
                    </div>
                </li>
                for r in recipes
            ]}
        </ul>
    </div>
}
