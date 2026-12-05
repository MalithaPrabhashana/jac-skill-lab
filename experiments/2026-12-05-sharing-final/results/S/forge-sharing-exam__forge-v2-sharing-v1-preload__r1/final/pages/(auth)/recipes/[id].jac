import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Recipe, get_recipe, share_recipe, unshare_recipe, get_shared_users, delete_recipe }

def:pub RecipeDetail -> JsxPage {
    has recipe: Recipe | None = None,
        ingredients_text: str = "",
        instructions: str = "",
        share_username: str = "",
        shared_users: list[str] = [],
        error: str = "",
        success: str = "";

    params = useParams();
    recipe_id: str = params["id"];
    nav = useNavigate();

    can with [recipe_id] entry { load(); }

    async def load {
        recipe = await get_recipe(recipe_id);
        if recipe is None { nav("/"); return; }
        ingredients_text = "\n".join(recipe.ingredients);
        instructions = recipe.instructions;
        shared_users = await get_shared_users(recipe_id);
    }

    async def save {
        if recipe is None { return; }
        lines: list[str] = ingredients_text.split("\n");
        recipe.ingredients = [line.strip() for line in lines if line.strip()];
        recipe.instructions = instructions.strip();
        success = "Recipe saved";
        error = "";
        shared_users = await get_shared_users(recipe_id);
    }

    async def share {
        if not share_username.strip() {
            error = "Username required";
            return;
        }
        ok: bool = False;
        ok = await share_recipe(recipe_id, share_username);
        if not ok {
            error = "Failed to share. Username may not exist or recipe already shared.";
            return;
        }
        error = "";
        success = "Recipe shared with " + share_username;
        share_username = "";
        shared_users = await get_shared_users(recipe_id);
    }

    async def unshare(username: str) {
        ok: bool = False;
        ok = await unshare_recipe(recipe_id, username);
        if not ok {
            error = "Failed to unshare";
            return;
        }
        error = "";
        success = "Stopped sharing with " + username;
        shared_users = await get_shared_users(recipe_id);
    }

    async def deleteRecipe {
        ok: bool = False;
        ok = await delete_recipe(recipe_id);
        if not ok {
            error = "Failed to delete";
            return;
        }
        nav("/");
    }

    <div>
        <Link to="/">← Back</Link>
        {recipe is not None and <div style={{"marginTop": "20px"}}>
            <h1>
                <input value={recipe.title if recipe else ""}
                    onChange={lambda (e: ChangeEvent) { if recipe is not None { recipe.title = e.target.value; } }}
                    style={{"fontSize": "24px", "padding": "8px", "width": "100%", "boxSizing": "border-box"}}/>
            </h1>

            <div style={{"marginTop": "20px"}}>
                <h2>Ingredients</h2>
                <textarea value={ingredients_text if recipe else ""}
                    onChange={lambda (e: ChangeEvent) { ingredients_text = e.target.value; }}
                    placeholder="One ingredient per line"
                    style={{"width": "100%", "height": "150px", "padding": "8px", "fontFamily": "monospace", "boxSizing": "border-box"}}/>
            </div>

            <div style={{"marginTop": "20px"}}>
                <h2>Instructions</h2>
                <textarea value={instructions if recipe else ""}
                    onChange={lambda (e: ChangeEvent) { instructions = e.target.value; }}
                    placeholder="Cooking instructions"
                    style={{"width": "100%", "height": "200px", "padding": "8px", "fontFamily": "monospace", "boxSizing": "border-box"}}/>
            </div>

            <div style={{"marginTop": "20px", "display": "flex", "gap": "10px"}}>
                <button onClick={lambda { save(); }} style={{"padding": "8px 16px", "cursor": "pointer"}}>Save Recipe</button>
                <button onClick={lambda { deleteRecipe(); }} style={{"padding": "8px 16px", "cursor": "pointer", "background": "#ff6b6b", "color": "white", "border": "none"}}>Delete</button>
            </div>

            {error and <p style={{"color": "red", "marginTop": "10px"}}>{error}</p>}
            {success and <p style={{"color": "green", "marginTop": "10px"}}>{success}</p>}

            <div style={{"marginTop": "30px", "borderTop": "1px solid #ddd", "paddingTop": "20px"}}>
                <h2>Share Recipe</h2>
                <div style={{"display": "flex", "gap": "10px", "marginBottom": "15px"}}>
                    <input placeholder="Username" value={share_username}
                        onChange={lambda (e: ChangeEvent) { share_username = e.target.value; }}
                        style={{"flex": "1", "padding": "8px"}}/>
                    <button onClick={lambda { share(); }} style={{"padding": "8px 16px", "cursor": "pointer"}}>Share</button>
                </div>

                {len(shared_users) > 0 and <div style={{"marginTop": "15px"}}>
                    <h3>Shared with:</h3>
                    <ul style={{"listStyle": "none", "padding": "0"}}>
                        {[
                            <li key={u} style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center", "padding": "8px", "background": "#f5f5f5", "marginBottom": "5px", "borderRadius": "4px"}}>
                                <span>{u}</span>
                                <button onClick={lambda { unshare(u); }} style={{"padding": "4px 8px", "cursor": "pointer"}}>Revoke</button>
                            </li>
                            for u in shared_users
                        ]}
                    </ul>
                </div>}
                {len(shared_users) == 0 and <p>Not shared with anyone yet.</p>}
            </div>
        </div>}
    </div>
}
