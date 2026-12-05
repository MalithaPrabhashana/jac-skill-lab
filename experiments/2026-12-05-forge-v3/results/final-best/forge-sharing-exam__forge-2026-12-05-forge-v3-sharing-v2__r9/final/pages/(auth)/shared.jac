import from "@jac/runtime" { Link }
import from store { shared_with_me, get_recipe }

def:pub SharedPage -> JsxPage {
    has shared: list[dict[str, str]] = [];
    has expanded: dict[str, bool] = {};

    can with entry { load(); }

    async def load {
        all_shared = await shared_with_me();
        shared = all_shared;
    }

    async def toggleRecipe(id: str) {
        expanded[id] = not expanded.get(id, False);
    }

    <div>
        <Link to="/" style={{"color": "#007bff", "textDecoration": "none", "marginBottom": "1.5rem", "display": "inline-block"}}>← Back to My Recipes</Link>

        <h1 style={{"marginBottom": "2rem"}}>🤝 Recipes Shared with Me</h1>

        {len(shared) == 0 and <p style={{"color": "#666"}}>No recipes shared with you yet.</p>}

        <ul style={{"listStyle": "none", "padding": "0"}}>
            {[
                <li key={item["id"]} style={{"padding": "1rem", "border": "1px solid #ddd", "borderRadius": "4px", "marginBottom": "1rem", "backgroundColor": "#fff"}}>
                    <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center", "cursor": "pointer"}} onClick={lambda { toggleRecipe(item["id"]); }}>
                        <div>
                            <div style={{"fontSize": "1.1rem", "fontWeight": "bold"}}>{item["title"]}</div>
                            <div style={{"fontSize": "0.9rem", "color": "#666", "marginTop": "0.25rem"}}>Shared by: {item["owner"]}</div>
                        </div>
                        <div style={{"fontSize": "1.5rem"}}>
                            {expanded.get(item["id"], False) and "▼" or "▶"}
                        </div>
                    </div>

                    {expanded.get(item["id"], False) and <div style={{"marginTop": "1rem", "borderTop": "1px solid #eee", "paddingTop": "1rem"}}>
                        <p style={{"margin": "0.5rem 0", "fontWeight": "bold"}}>Ingredients:</p>
                        <p style={{"margin": "0.5rem 0", "whiteSpace": "preWrap"}}>Loading...</p>
                    </div>}
                </li>
                for item in shared
            ]}
        </ul>
    </div>
}
