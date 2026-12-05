import from "@jac/runtime" { Link }
import from store { Recipe, shared_with_me }

def:pub SharedWithMe -> JsxPage {
    has recipes: list[tuple[str, Recipe]] = [];

    can with entry { load(); }

    async def load {
        recipes = await shared_with_me();
    }

    <div>
        <h1>Recipes Shared with Me</h1>

        <div>
            {len(recipes) == 0 and <p style={{ color: "#7f8c8d", fontSize: "1.1rem" }}>No recipes have been shared with you yet.</p>}
            {len(recipes) > 0 and <div>
                <div>
                    {[
                        <div key={jid(r[1])} style={{ backgroundColor: "white", padding: "1.5rem", marginBottom: "1rem", borderRadius: "8px", boxShadow: "0 2px 8px rgba(0,0,0,0.1)" }}>
                            <p style={{ color: "#7f8c8d", fontSize: "0.9rem", marginBottom: "0.5rem" }}>From: {r[0]}</p>
                            <h3 style={{ marginTop: "0", marginBottom: "0.5rem" }}>{r[1].title}</h3>
                            <p style={{ color: "#555", marginBottom: "1rem", whiteSpace: "pre-wrap", maxHeight: "100px", overflow: "hidden" }}>
                                <strong>Ingredients:</strong> {r[1].ingredients[0:150]}{"..." if len(r[1].ingredients) > 150 else ""}
                            </p>
                            <Link
                                to={"/recipe/" + jid(r[1])}
                                style={{ color: "#3498db", textDecoration: "none", fontWeight: "bold" }}
                            >
                                View Recipe
                            </Link>
                        </div>
                        for r in recipes
                    ]}
                </div>
            </div>}
        </div>
    </div>
}
