import from "@jac/runtime" { Link, useParams }
import from store { get_shared_recipe_info }

def:pub SharedRecipePage -> JsxPage {
    has recipe_info: dict[str, str] | None = None,
        loading: bool = True,
        viewer_username: str = "";

    params = useParams();
    owner: str = params["owner"];
    recipe_id: str = params["id"];

    can with [owner, recipe_id] entry {
        viewer_username = "";
        load();
    }

    async def load {
        loading = True;
        recipe_info = await get_shared_recipe_info(owner, recipe_id, viewer_username);
        loading = False;
    }

    <div>
        {loading and <div style={{"textAlign": "center", "padding": "2rem"}}>Loading...</div>}

        {not loading and recipe_info is None and <div style={{"maxWidth": "1200px", "margin": "0 auto", "padding": "2rem"}}>
            <p style={{"color": "#ff6b6b"}}>Recipe not found or not shared with you</p>
            <Link to="/">Back to recipes</Link>
        </div>}

        {not loading and recipe_info is not None and <div style={{"maxWidth": "1200px", "margin": "0 auto", "padding": "2rem"}}>
            <Link to="/" style={{"marginBottom": "1rem", "display": "block", "color": "#2196F3"}}>Back to recipes</Link>

            <div style={{"backgroundColor": "white", "padding": "2rem", "borderRadius": "8px", "boxShadow": "0 2px 4px rgba(0,0,0,0.1)"}}>
                <h1 style={{"marginTop": "0"}}>{recipe_info["title"]}</h1>

                <p style={{"color": "#666", "marginBottom": "1.5rem"}}>
                    Shared by: <strong>{owner}</strong>
                </p>

                <div style={{"display": "grid", "gridTemplateColumns": "1fr 1fr", "gap": "2rem"}}>
                    <div>
                        <h2>Ingredients</h2>
                        <p style={{"whiteSpace": "pre-wrap"}}>{recipe_info["ingredients"]}</p>
                    </div>

                    <div>
                        <h2>Instructions</h2>
                        <p style={{"whiteSpace": "pre-wrap"}}>{recipe_info["instructions"]}</p>
                    </div>
                </div>
            </div>
        </div>}
    </div>
}
