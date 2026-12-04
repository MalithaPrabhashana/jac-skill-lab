import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { get_recipe, share_recipe, unshare_recipe, get_shared_users, Recipe }

def:pub RecipeDetail -> JsxPage {
    has recipe: Recipe | None = None;
    has shared_with: list[str] = [];
    has share_username: str = "";
    has share_error: str = "";
    has share_success: str = "";

    params = useParams();
    recipe_id: str = params["id"];
    nav = useNavigate();

    can with [recipe_id] entry {
        load();
    }

    async def load {
        recipe = await get_recipe(recipe_id);
        if recipe is None {
            nav("/");
            return;
        }
        shared_with = await get_shared_users(recipe_id);
        share_error = "";
        share_success = "";
    }

    async def doShare(e: FormEvent) {
        e.preventDefault();
        if not share_username.strip() {
            share_error = "Username required";
            return;
        }
        ok: bool = False;
        ok = await share_recipe(recipe_id, share_username);
        if not ok {
            share_error = "Failed to share (user not found or is you)";
            return;
        }
        share_error = "";
        share_success = "Recipe shared!";
        share_username = "";
        await load();
    }

    async def unshare(username: str) {
        ok: bool = False;
        ok = await unshare_recipe(recipe_id, username);
        if ok {
            await load();
        }
    }

<>{recipe and <div>
        <Link to="/" style={{"textDecoration": "none", "marginBottom": "10px"}}>← Back to My Recipes</Link>
        <h2>{recipe.title}</h2>

        <div style={{"marginBottom": "20px"}}>
            <h3>Ingredients</h3>
            <pre style={{"whiteSpace": "pre-wrap", "wordWrap": "break-word", "backgroundColor": "#f5f5f5", "padding": "10px", "borderRadius": "4px"}}>
                {recipe.ingredients}
            </pre>
        </div>

        <div style={{"marginBottom": "20px"}}>
            <h3>Instructions</h3>
            <pre style={{"whiteSpace": "pre-wrap", "wordWrap": "break-word", "backgroundColor": "#f5f5f5", "padding": "10px", "borderRadius": "4px"}}>
                {recipe.instructions}
            </pre>
        </div>

        <div style={{"marginBottom": "20px", "padding": "15px", "border": "1px solid #ddd", "borderRadius": "8px"}}>
            <h3>Share Recipe</h3>
            <form onSubmit={doShare}>
                <div style={{"display": "flex", "gap": "10px", "marginBottom": "10px"}}>
                    <input placeholder="Username to share with" value={share_username}
                        onChange={lambda (e: ChangeEvent) { share_username = e.target.value; }}
                        style={{"flex": "1", "padding": "8px"}}/>
                    <button type="submit" style={{"padding": "8px 15px"}}>Share</button>
                </div>
            </form>
            {share_error and <p style={{"color": "red"}}>{share_error}</p>}
            {share_success and <p style={{"color": "green"}}>{share_success}</p>}

            {len(shared_with) > 0 and <div style={{"marginTop": "15px"}}>
                <h4>Shared with:</h4>
                <ul style={{"listStyle": "none", "padding": "0"}}>
                    {[
                        <li key={u} style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center", "padding": "8px", "backgroundColor": "#f9f9f9", "marginBottom": "5px", "borderRadius": "4px"}}>
                            <span>{u}</span>
                            <button onClick={lambda { unshare(u); }} style={{"padding": "4px 8px", "fontSize": "12px"}}>Unshare</button>
                        </li>
                        for u in shared_with
                    ]}
                </ul>
            </div>}
            {len(shared_with) == 0 and <p style={{"color": "#666"}}>Not shared with anyone yet</p>}
        </div>
    </div>}
    {recipe is None and <div>
        <p>Recipe not found</p>
        <Link to="/">Back to My Recipes</Link>
    </div>}</>
}
