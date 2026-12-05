import from "@jac/runtime" { Link, useNavigate }
import from store { list_recipes, get_available_recipes }

def:pub HomePage -> JsxPage {
    has recipes: list[dict[str, any]] = [],
        username: str = "",
        loading: bool = True;

    can with entry { load(); }

    async def load {
        username = "user";
        recipes = await get_available_recipes(username);
        loading = False;
    }

    <div>
        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center", "marginBottom": "30px"}}>
            <h1>My Recipes</h1>
            <Link to="/create" style={{"padding": "10px 20px", "background": "#4CAF50", "color": "white", "textDecoration": "none", "borderRadius": "4px"}}>
                + New Recipe
            </Link>
        </div>

        {loading and <p>Loading...</p>}

        {not loading and len(recipes) == 0 and <p style={{"color": "#666", "fontSize": "16px"}}>No recipes yet. Create your first one!</p>}

        {not loading and len(recipes) > 0 and <div style={{"display": "grid", "gridTemplateColumns": "repeat(auto-fill, minmax(300px, 1fr))", "gap": "20px"}}>
            {[
                <Link
                    to={"/recipe/" + r["id"]}
                    key={r["id"]}
                    style={{
                        "padding": "20px",
                        "border": "1px solid #ddd",
                        "borderRadius": "8px",
                        "textDecoration": "none",
                        "color": "inherit",
                        "boxShadow": "0 2px 4px rgba(0,0,0,0.1)",
                        "transition": "boxShadow 0.2s"
                    }}
                >
                    <h3 style={{"marginTop": 0}}>{r["title"]}</h3>
                    <p style={{"color": "#666", "fontSize": "14px"}}>By {r["owner"]}{not r["own"] and " (shared with you)" or ""}</p>
                </Link>
                for r in recipes
            ]}
        </div>}
    </div>
}
