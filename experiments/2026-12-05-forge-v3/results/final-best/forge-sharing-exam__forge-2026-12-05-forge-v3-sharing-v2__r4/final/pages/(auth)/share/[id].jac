import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { get_recipe, share_recipe, unshare_recipe, Recipe }

def:pub ShareRecipePage -> JsxPage {
    has recipe: Recipe | None = None,
        usr: str = "",
        stat: str = "";

    params = useParams();
    recipe_id: str = params["id"];
    nav = useNavigate();

    can with [recipe_id] entry { load(); }

    async def load {
        recipe = await get_recipe(recipe_id);
    }

    async def share {
        if not usr.strip() {
            stat = "Enter a username";
            return;
        }
        result: bool = False;
        result = await share_recipe(recipe_id, usr);
        if result {
            stat = f"Shared with {usr}!";
            usr = "";
        } else {
            stat = "Could not share (user not found or already shared)";
        }
    }

    async def unshare {
        result: bool = False;
        result = await unshare_recipe(recipe_id, usr);
        if result {
            stat = f"Stopped sharing with {usr}";
            usr = "";
        } else {
            stat = "Could not unshare";
        }
    }

    <div style={{"maxWidth": "500px", "margin": "20px auto", "fontFamily": "sans-serif", "padding": "0 20px"}}>
        <Link to={f"/recipe/{recipe_id}"} style={{"color": "#0066cc", "textDecoration": "none"}}>← Back to recipe</Link>

        {recipe is not None and <div style={{"marginTop": "20px", "padding": "20px", "backgroundColor": "#fffacd", "borderRadius": "8px", "border": "1px solid #ddd"}}>
            <h2>Share Recipe</h2>
            <div style={{"display": "flex", "flexDirection": "column", "gap": "10px"}}>
                <input type="text" placeholder="Username to share with" value={usr}
                    onChange={lambda (e: ChangeEvent) { usr = e.target.value; }}
                    style={{"padding": "8px", "boxSizing": "border-box"}}/>
                <div style={{"display": "flex", "gap": "10px"}}>
                    <button onClick={lambda { share(); }} style={{"flex": "1", "padding": "10px", "backgroundColor": "#FF9800", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Share</button>
                    <button onClick={lambda { unshare(); }} style={{"flex": "1", "padding": "10px", "backgroundColor": "#757575", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Unshare</button>
                </div>
                {stat and <p style={{"marginTop": "10px", "padding": "10px", "backgroundColor": "white", "borderRadius": "4px"}}>{stat}</p>}
            </div>
        </div>}

        {recipe is None and <p>Recipe not found</p>}
    </div>
}
