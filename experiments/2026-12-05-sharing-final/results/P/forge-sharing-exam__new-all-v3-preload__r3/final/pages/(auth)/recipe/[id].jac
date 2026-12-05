import from "@jac/runtime" { Link, useNavigate, useParams }
import from store { Recipe, get_recipe, share_recipe, unshare_recipe, delete_recipe }

def:pub RecipePage -> JsxPage {
    has recipe: Recipe | None = None,
        share_username: str = "",
        share_error: str = "",
        is_owner: bool = False,
        loading: bool = True,
        username: str = "user";

    params = useParams();
    recipe_id: str = params["id"];
    nav = useNavigate();

    can with [recipe_id] entry { load(); }

    async def load {
        loading = True;
        recipe = await get_recipe(recipe_id, username);
        loading = False;
        if recipe is not None {
            is_owner = recipe.owner_username == username;
        }
    }

    async def do_share {
        if not share_username.strip() {
            share_error = "Enter a username";
            return;
        }
        if recipe is None {
            share_error = "Recipe not found";
            return;
        }
        if share_username.strip() == recipe.owner_username {
            share_error = "Cannot share with yourself";
            return;
        }
        ok: bool = False;
        ok = await share_recipe(recipe_id, recipe.owner_username, share_username.strip());
        if not ok {
            share_error = "Already shared with this user or invalid username";
            return;
        }
        share_username = "";
        share_error = "";
        await load();
    }

    async def do_unshare(shared_user: str) {
        if recipe is None {
            return;
        }
        ok: bool = False;
        ok = await unshare_recipe(recipe_id, recipe.owner_username, shared_user);
        if ok {
            await load();
        }
    }

    async def do_delete {
        if recipe is None {
            return;
        }
        ok: bool = False;
        ok = await delete_recipe(recipe_id, recipe.owner_username);
        if ok {
            nav("/");
        }
    }

    <div style={{ fontFamily: "system-ui, sans-serif", maxWidth: "800px", margin: "20px auto" }}>
        {loading and <p>Loading...</p>}
        
        {(loading == False) and recipe is None and <div>
            <p>Recipe not found</p>
            <Link to="/">Back to recipes</Link>
        </div>}
        
        {recipe is not None and <div>
            <Link to="/" style={{ textDecoration: "none", color: "#0066cc" }}>← Back</Link>
            <h1>{recipe.title}</h1>
            {(is_owner == False) and <p style={{ fontSize: "14px", color: "#666" }}>Shared by {recipe.owner_username}</p>}

            <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: "30px", marginTop: "30px" }}>
                <div>
                    <h3>Ingredients</h3>
                    <pre style={{ whiteSpace: "pre-wrap", wordWrap: "break-word", backgroundColor: "#f5f5f5", padding: "15px", borderRadius: "4px" }}>{recipe.ingredients}</pre>
                </div>
                <div>
                    <h3>Instructions</h3>
                    <pre style={{ whiteSpace: "pre-wrap", wordWrap: "break-word", backgroundColor: "#f5f5f5", padding: "15px", borderRadius: "4px" }}>{recipe.instructions}</pre>
                </div>
            </div>

            {is_owner and <div style={{ marginTop: "30px", border: "1px solid #ddd", padding: "15px", borderRadius: "4px", backgroundColor: "#f9f9f9" }}>
                <h3>Share Recipe</h3>
                <div style={{ display: "flex", gap: "10px", marginBottom: "10px" }}>
                    <input placeholder="Username to share with" value={share_username}
                        onChange={lambda (e: ChangeEvent) { share_username = e.target.value; }}
                        style={{ flex: 1, padding: "10px", border: "1px solid #ccc", borderRadius: "4px" }}/>
                    <button onClick={lambda { do_share(); }} style={{ padding: "10px 20px", cursor: "pointer", backgroundColor: "#0066cc", color: "white", border: "none", borderRadius: "4px" }}>Share</button>
                </div>
                {share_error and <p style={{ color: "red", fontSize: "14px" }}>{share_error}</p>}

                {len(recipe.shared_with) > 0 and <div style={{ marginTop: "15px" }}>
                    <h4>Shared With</h4>
                    <ul style={{ listStyle: "none", padding: 0 }}>
                        {[
                            <li key={u} style={{ display: "flex", justifyContent: "space-between", alignItems: "center", padding: "8px", backgroundColor: "white", marginBottom: "5px", borderRadius: "4px", border: "1px solid #e0e0e0" }}>
                                <span>{u}</span>
                                <button onClick={lambda { do_unshare(u); }} style={{ padding: "5px 10px", cursor: "pointer", backgroundColor: "#ff4444", color: "white", border: "none", borderRadius: "4px", fontSize: "12px" }}>Unshare</button>
                            </li>
                            for u in recipe.shared_with
                        ]}
                    </ul>
                </div>}
            </div>}

            {is_owner and <div style={{ marginTop: "20px" }}>
                <button onClick={lambda { do_delete(); }} style={{ padding: "10px 20px", cursor: "pointer", backgroundColor: "#ff4444", color: "white", border: "none", borderRadius: "4px" }}>Delete Recipe</button>
            </div>}
        </div>}
    </div>
}
