import from "@jac/runtime" { Link }
import from store { Recipe, list_shared_with_me }

def:pub SharedPage -> JsxPage {
    has recipes: list[Recipe] = [];

    can with entry { load(); }

    async def load {
        recipes = await list_shared_with_me();
    }

    <div style={{ maxWidth: "800px", margin: "0 auto" }}>
        <h2>Shared with Me</h2>

        {len(recipes) == 0 and <p>No recipes have been shared with you yet.</p>}
        {[
            <div key={jid(r)} style={{ marginBottom: "15px", border: "1px solid #ddd", padding: "15px", borderRadius: "5px", backgroundColor: "#f9f9f9" }}>
                <h3>{r.title}</h3>
                <p><strong>Ingredients:</strong></p>
                <ul>
                    {[<li key={ing}>{ing}</li> for ing in r.ingredients]}
                </ul>
                <p><strong>Instructions:</strong></p>
                <p style={{ whiteSpace: "pre-wrap", backgroundColor: "#fff", padding: "10px", borderRadius: "3px" }}>
                    {r.instructions}
                </p>
            </div>
            for r in recipes
        ]}
    </div>
}
