import from "@jac/runtime" { Link, useParams, useNavigate, useLocation }
import from store { Recipe, get_recipe, share_recipe, unshare_recipe }

def:pub RecipeDetailPage -> JsxPage {
    has recipe: Recipe | None = None;
    has username: str = "demo_user";
    has share_username: str = "";
    has error: str = "";
    has success: str = "";

    params = useParams();
    recipe_id: str = params["id"];
    nav = useNavigate();
    loc = useLocation();

    can with [recipe_id, loc.pathname] entry {
        load();
    }

    async def load {
        recipe = await get_recipe(recipe_id, username);
    }

    async def share(e: FormEvent) {
        e.preventDefault();
        if not share_username.strip() { error = "Username is required"; return; }
        if share_username == username { error = "You can't share with yourself"; return; }

        ok: bool = False;
        ok = await share_recipe(recipe_id, share_username, username);
        if not ok {
            error = "Failed to share recipe";
            return;
        }
        error = "";
        success = "Recipe shared with " + share_username + "!";
        share_username = "";
        await load();
    }

    async def unshare(u: str) {
        ok: bool = False;
        ok = await unshare_recipe(recipe_id, u, username);
        if ok {
            await load();
        }
    }

    if recipe is None {
        return <div><p>Recipe not found or access denied.</p><Link to="/">Back home</Link></div>;
    }

    <div>
        <Link to="/">← Back</Link>
        <h1>{recipe.title}</h1>
        <p>By {recipe.owner}</p>

        <div>
            <div>
                <h2>Ingredients</h2>
                <div>{recipe.ingredients}</div>
            </div>
            <div>
                <h2>Instructions</h2>
                <div>{recipe.instructions}</div>
            </div>
        </div>

        {recipe.owner == username and <div>
            <h2>Share this recipe</h2>
            {error and <p>{error}</p>}
            {success and <p>{success}</p>}
            <form onSubmit={share}>
                <input type="text" placeholder="Username to share with" value={share_username}
                    onChange={lambda (e: ChangeEvent) { share_username = e.target.value; error = ""; success = ""; }}/>
                <button type="submit">Share</button>
            </form>

            {len(recipe.shared_with) > 0 and <div>
                <p>Shared with:</p>
                <ul>
                    {[
                        <li key={u}>
                            <span>{u}</span>
                            <button onClick={lambda { unshare(u); }}>Remove</button>
                        </li>
                        for u in recipe.shared_with
                    ]}
                </ul>
            </div>}
        </div>}
    </div>
}
