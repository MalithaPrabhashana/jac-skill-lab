import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Recipe, get_recipe, share_recipe, unshare_recipe }

def render_detail(r: Recipe | None, uname: str, sname: str, serr: str, ssucc: str) -> JsxElement {
    if r is None { return <p>Error</p>; }
    <div style={{ maxWidth: "600px" }}>
        <h1>{r.title}</h1>
        <p style={{ color: "#666" }}>By: {r.owner_username}</p>

        <section style={{ marginBottom: "20px" }}>
            <h2>Ingredients</h2>
            <pre style={{ backgroundColor: "#f5f5f5", padding: "10px", borderRadius: "4px", overflow: "auto" }}>{r.ingredients}</pre>
        </section>

        <section style={{ marginBottom: "20px" }}>
            <h2>Instructions</h2>
            <pre style={{ backgroundColor: "#f5f5f5", padding: "10px", borderRadius: "4px", overflow: "auto" }}>{r.instructions}</pre>
        </section>

        {r.owner_username == uname if <section style={{ borderTop: "1px solid #ddd", paddingTop: "20px" }}>
            <h2>Share Recipe</h2>
            <div style={{ display: "flex", gap: "10px", marginBottom: "10px" }}>
                <input type="text" placeholder="Username to share with" value={sname} style={{ flex: 1, padding: "8px" }}/>
                <button style={{ padding: "8px 15px", backgroundColor: "#4CAF50", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}>Share</button>
            </div>
            {serr if <p style={{ color: "red" }}>{serr}</p> else <></>}
            {ssucc if <p style={{ color: "green" }}>{ssucc}</p> else <></>}

            {len(r.shared_with) > 0 if <div style={{ marginTop: "15px" }}>
                <h3>Currently shared with:</h3>
                <ul>
                    {[
                        <li key={u} style={{ marginBottom: "10px" }}>
                            <span>{u}</span>
                            <button style={{ marginLeft: "10px", padding: "3px 8px", fontSize: "0.85em", backgroundColor: "#f44336", color: "white", border: "none", borderRadius: "3px", cursor: "pointer" }}>Unshare</button>
                        </li>
                        for u in r.shared_with
                    ]}
                </ul>
            </div> else <></>}
        </section> else <></>}
    </div>
}

def:pub RecipeDetailPage -> JsxPage {
    has recipe: Recipe | None = None,
        username: str = "testuser",
        share_username: str = "",
        share_error: str = "",
        share_success: str = "";

    params = useParams();
    recipe_id: str = params["id"];
    nav = useNavigate();

    can with [recipe_id] entry { load(); }

    async def load {
        recipe = await get_recipe(recipe_id);
    }

    async def share {
        if not share_username.strip() {
            share_error = "Enter a username";
            return;
        }
        if await share_recipe(recipe_id, username, share_username.strip()) {
            share_success = "Shared with " + share_username;
            share_username = "";
            share_error = "";
            await load();
        } else {
            share_error = "Could not share";
        }
    }

    async def unshare(target_username: str) {
        if await unshare_recipe(recipe_id, username, target_username) {
            share_success = "Unshared from " + target_username;
            await load();
        }
    }

    <div>
        <Link to="/" style={{ textDecoration: "none", color: "#2196F3", marginBottom: "20px", display: "block" }}>← Back</Link>
        {render_detail(recipe, username, share_username, share_error, share_success)}
    </div>
}
