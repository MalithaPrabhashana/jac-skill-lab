import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Recipe, get_recipe, update_recipe, delete_recipe, share_recipe, unshare_recipe }

def:pub RecipeDetail -> JsxPage {
    has recipe: Recipe | None = None,
        editing: bool = False,
        title: str = "",
        ingredients: str = "",
        instructions: str = "",
        shareUsername: str = "",
        shareError: str = "",
        shareSuccess: str = "";

    params = useParams();
    recipeId: str = params["id"];
    nav = useNavigate();

    can with [recipeId] entry { load(); }

    async def load {
        recipe = await get_recipe(recipeId);
        if recipe {
            title = recipe.title;
            ingredients = recipe.ingredients;
            instructions = recipe.instructions;
        }
        editing = False;
        shareUsername = "";
        shareError = "";
        shareSuccess = "";
    }

    async def doUpdate(e: FormEvent) {
        e.preventDefault();
        if not title.strip() or not ingredients.strip() or not instructions.strip() {
            shareError = "All fields are required";
            return;
        }
        ok: bool = False;
        ok = await update_recipe(recipeId, title, ingredients, instructions);
        if not ok {
            shareError = "Failed to update recipe";
            return;
        }
        await load();
    }

    async def doDelete {
        if confirm("Delete this recipe?") {
            ok: bool = False;
            ok = await delete_recipe(recipeId);
            if ok {
                nav("/");
            }
        }
    }

    async def doShare(e: FormEvent) {
        e.preventDefault();
        if not shareUsername.strip() {
            shareError = "Username is required";
            return;
        }
        ok: bool = False;
        ok = await share_recipe(recipeId, shareUsername);
        if not ok {
            shareError = "Failed to share. User may not exist or already has access.";
            return;
        }
        shareError = "";
        shareSuccess = "Shared with " + shareUsername;
        shareUsername = "";
    }

    async def doUnshare(username: str) {
        ok: bool = False;
        ok = await unshare_recipe(recipeId, username);
        if ok {
            await load();
        }
    }

    <div>
        {recipe and <div>
            <Link to="/">← Back to Recipes</Link>
            <div style={{"marginTop": "20px"}}>
                {not editing and <div>
                    <h1>{recipe.title}</h1>
                    <div style={{"marginBottom": "20px", "lineHeight": "1.6"}}>
                        <h2>Ingredients</h2>
                        <pre style={{"whiteSpace": "pre-wrap", "fontFamily": "monospace"}}>{recipe.ingredients}</pre>
                    </div>
                    <div style={{"marginBottom": "20px", "lineHeight": "1.6"}}>
                        <h2>Instructions</h2>
                        <pre style={{"whiteSpace": "pre-wrap", "fontFamily": "monospace"}}>{recipe.instructions}</pre>
                    </div>
                    <div style={{"display": "flex", "gap": "10px"}}>
                        <button onClick={lambda { editing = True; }}>Edit</button>
                        <button onClick={lambda { doDelete(); }} style={{"backgroundColor": "#cc0000", "color": "white"}}>Delete</button>
                    </div>
                </div>}
                {editing and <form onSubmit={doUpdate} style={{"display": "flex", "flexDirection": "column", "gap": "15px"}}>
                    <div>
                        <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>Title</label>
                        <input type="text" value={title}
                            onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                            style={{"width": "100%", "padding": "8px", "boxSizing": "border-box"}}/>
                    </div>
                    <div>
                        <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>Ingredients</label>
                        <textarea value={ingredients}
                            onChange={lambda (e: ChangeEvent) { ingredients = e.target.value; }}
                            rows={5}
                            style={{"width": "100%", "padding": "8px", "boxSizing": "border-box", "fontFamily": "monospace"}}/>
                    </div>
                    <div>
                        <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>Instructions</label>
                        <textarea value={instructions}
                            onChange={lambda (e: ChangeEvent) { instructions = e.target.value; }}
                            rows={5}
                            style={{"width": "100%", "padding": "8px", "boxSizing": "border-box", "fontFamily": "monospace"}}/>
                    </div>
                    <div style={{"display": "flex", "gap": "10px"}}>
                        <button type="submit" style={{"flex": "1", "padding": "10px"}}>Save</button>
                        <button type="button" onClick={lambda { editing = False; }} style={{"flex": "1", "padding": "10px"}}>Cancel</button>
                    </div>
                </form>}
            </div>
            <div style={{"marginTop": "30px", "borderTop": "2px solid #ddd", "paddingTop": "20px"}}>
                <h2>Share Recipe</h2>
                <form onSubmit={doShare} style={{"display": "flex", "gap": "10px", "marginBottom": "15px"}}>
                    <input type="text" value={shareUsername}
                        onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}
                        placeholder="Username to share with"
                        style={{"flex": "1", "padding": "8px"}}/>
                    <button type="submit" style={{"padding": "8px 15px"}}>Share</button>
                </form>
                {shareError and <p style={{"color": "red"}}>{shareError}</p>}
                {shareSuccess and <p style={{"color": "green"}}>{shareSuccess}</p>}
            </div>
        </div>}
        {recipe is None and <p>Recipe not found</p>}
    </div>
}
