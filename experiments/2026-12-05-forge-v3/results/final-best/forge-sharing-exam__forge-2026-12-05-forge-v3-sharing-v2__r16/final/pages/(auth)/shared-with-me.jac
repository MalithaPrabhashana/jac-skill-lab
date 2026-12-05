import from "@jac/runtime" { Link }
import from store { Recipe, list_shared_with_me }

def:pub SharedWithMe -> JsxPage {
    has shared_recipes: list[tuple[str, Recipe]] = [];

    can with entry { load(); }

    async def load {
        shared_recipes = await list_shared_with_me();
    }

    <div>
        <h1>Recipes Shared with Me</h1>

        {len(shared_recipes) == 0 and <p style={{ color: "#666" }}>No recipes have been shared with you yet.</p>}

        <div style={{ display: "grid", gridTemplateColumns: "repeat(auto-fill, minmax(300px, 1fr))", gap: "15px" }}>
            {[
                <div key={i} style={{ border: "1px solid #ddd", padding: "15px", borderRadius: "8px", boxShadow: "0 2px 4px rgba(0,0,0,0.1)" }}>
                    <p style={{ margin: "0 0 10px 0", color: "#666", fontSize: "0.9em" }}>
                        Shared by: <strong>{shared_recipes[i][0]}</strong>
                    </p>
                    <h3 style={{ margin: "0 0 10px 0" }}>{shared_recipes[i][1].title}</h3>
                    <p style={{ margin: "5px 0", color: "#666", fontSize: "0.9em" }}>
                        Ingredients: {len(shared_recipes[i][1].ingredients.split(chr(10)))} items
                    </p>
                    <div style={{ marginTop: "10px" }}>
                        <div style={{ padding: "12px", backgroundColor: "#f0f0f0", borderRadius: "4px", fontSize: "0.85em", lineHeight: "1.4" }}>
                            <strong style={{ display: "block", marginBottom: "5px" }}>Quick preview:</strong>
                            {len(shared_recipes[i][1].ingredients.strip()) > 0 and <>{shared_recipes[i][1].ingredients.strip()}</> }
                        </div>
                    </div>
                </div>
                for i in range(len(shared_recipes))
            ]}
        </div>
    </div>
}
