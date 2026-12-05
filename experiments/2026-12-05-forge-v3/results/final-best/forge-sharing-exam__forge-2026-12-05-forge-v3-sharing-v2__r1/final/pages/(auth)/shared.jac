import from "@jac/runtime" { Link }
import from sharing { shared_with_me }

def:pub SharedRecipes -> JsxPage {
    has recipes: list[tuple[str, str, str, str]] = [];

    can with entry { load(); }

    async def load {
        recipes = await shared_with_me();
    }

    <div style={{"padding": "2rem"}}>
        <h1>Shared with Me</h1>

        {len(recipes) == 0 and <p>No recipes shared with you yet.</p>}

        {len(recipes) > 0 and <ul style={{"listStyle": "none", "padding": "0"}}>
            {[
                <li key={r[0]} style={{"padding": "1rem", "border": "1px solid #ddd", "marginBottom": "0.5rem", "borderRadius": "0.25rem"}}>
                    <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "flex-start"}}>
                        <div style={{"flex": "1"}}>
                            <h3 style={{"margin": "0 0 0.5rem 0", "fontSize": "1.1rem"}}>{r[1]}</h3>
                            <h4 style={{"margin": "0.5rem 0", "fontSize": "0.95rem", "fontWeight": "bold", "color": "#666"}}>Ingredients</h4>
                            <pre style={{"backgroundColor": "#f5f5f5", "padding": "0.75rem", "borderRadius": "0.25rem", "whiteSpace": "pre-wrap", "fontFamily": "monospace", "margin": "0.5rem 0", "fontSize": "0.9rem"}}>{r[2]}</pre>
                            <h4 style={{"margin": "0.5rem 0", "fontSize": "0.95rem", "fontWeight": "bold", "color": "#666"}}>Instructions</h4>
                            <pre style={{"backgroundColor": "#f5f5f5", "padding": "0.75rem", "borderRadius": "0.25rem", "whiteSpace": "pre-wrap", "fontFamily": "monospace", "margin": "0.5rem 0", "fontSize": "0.9rem"}}>{r[3]}</pre>
                        </div>
                    </div>
                </li>
                for r in recipes
            ]}
        </ul>}
    </div>
}
