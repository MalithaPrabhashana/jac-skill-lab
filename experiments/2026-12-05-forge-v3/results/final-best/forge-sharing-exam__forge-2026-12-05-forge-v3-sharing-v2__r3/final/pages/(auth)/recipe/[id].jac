import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { get_recipe, remove_recipe, update_recipe, share_recipe, unshare_recipe, Recipe }

def:pub RecipeDetailPage -> JsxPage {
    has recipe: Recipe | None = None,
        isEditing: bool = False,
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
        if recipe is not None {
            title = recipe.title;
            ingredients = recipe.ingredients;
            instructions = recipe.instructions;
        }
        shareError = "";
        shareSuccess = "";
    }

    async def deleteRecipe {
        ok: bool = False;
        ok = await remove_recipe(recipeId);
        if ok { nav("/"); }
    }

    async def saveEdit {
        ok: bool = False;
        ok = await update_recipe(recipeId, title, ingredients, instructions);
        if ok {
            isEditing = False;
            await load();
        }
    }

    async def shareWithUser {
        if not shareUsername.strip() {
            shareError = "Enter a username";
            return;
        }
        ok: bool = False;
        ok = await share_recipe(recipeId, shareUsername);
        if ok {
            shareSuccess = "Shared with " + shareUsername;
            shareUsername = "";
        } else {
            shareError = "Failed to share - user not found";
        }
    }

    async def unshareWithUser {
        if not shareUsername.strip() {
            shareError = "Enter a username";
            return;
        }
        ok: bool = False;
        ok = await unshare_recipe(recipeId, shareUsername);
        if ok {
            shareSuccess = "Stopped sharing with " + shareUsername;
            shareUsername = "";
        } else {
            shareError = "Failed to unshare";
        }
    }

    <>
        {recipe is None and <div><p>Recipe not found</p><Link to="/">Back</Link></div>}
        {recipe is not None and <div style={{"maxWidth": "800px", "margin": "20px auto"}}>
            <div style={{"marginBottom": "20px"}}>
                <Link to="/" style={{"color": "#2196F3", "textDecoration": "none"}}>← Back</Link>
            </div>

            {not isEditing and <div>
                <h2>{title}</h2>
                <div style={{"backgroundColor": "#f5f5f5", "padding": "15px", "borderRadius": "4px", "marginBottom": "15px"}}>
                    <h3>Ingredients</h3>
                    <pre style={{"whiteSpace": "pre-wrap", "wordWrap": "break-word"}}>{ingredients}</pre>
                </div>
                <div style={{"backgroundColor": "#f5f5f5", "padding": "15px", "borderRadius": "4px", "marginBottom": "15px"}}>
                    <h3>Instructions</h3>
                    <pre style={{"whiteSpace": "pre-wrap", "wordWrap": "break-word"}}>{instructions}</pre>
                </div>
                <div style={{"display": "flex", "gap": "10px"}}>
                    <button onClick={lambda { isEditing = True; }} style={{"padding": "10px 20px", "backgroundColor": "#2196F3", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Edit</button>
                    <button onClick={lambda { deleteRecipe(); }} style={{"padding": "10px 20px", "backgroundColor": "#ff4444", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Delete</button>
                </div>
            </div>}

            {isEditing and <div style={{"display": "flex", "flexDirection": "column", "gap": "15px"}}>
                <div>
                    <label style={{"display": "block", "marginBottom": "5px"}}>Title</label>
                    <input type="text" value={title}
                        onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                        style={{"width": "100%", "padding": "10px", "fontSize": "16px", "border": "1px solid #ccc", "borderRadius": "4px", "boxSizing": "border-box"}}/>
                </div>
                <div>
                    <label style={{"display": "block", "marginBottom": "5px"}}>Ingredients</label>
                    <textarea value={ingredients}
                        onChange={lambda (e: ChangeEvent) { ingredients = e.target.value; }}
                        style={{"width": "100%", "padding": "10px", "fontSize": "16px", "border": "1px solid #ccc", "borderRadius": "4px", "minHeight": "120px", "fontFamily": "monospace", "boxSizing": "border-box"}}/>
                </div>
                <div>
                    <label style={{"display": "block", "marginBottom": "5px"}}>Instructions</label>
                    <textarea value={instructions}
                        onChange={lambda (e: ChangeEvent) { instructions = e.target.value; }}
                        style={{"width": "100%", "padding": "10px", "fontSize": "16px", "border": "1px solid #ccc", "borderRadius": "4px", "minHeight": "150px", "fontFamily": "monospace", "boxSizing": "border-box"}}/>
                </div>
                <div style={{"display": "flex", "gap": "10px"}}>
                    <button onClick={lambda { saveEdit(); }} style={{"padding": "10px 20px", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Save</button>
                    <button onClick={lambda { isEditing = False; }} style={{"padding": "10px 20px", "backgroundColor": "#999", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Cancel</button>
                </div>
            </div>}

            <div style={{"marginTop": "30px", "borderTop": "2px solid #ddd", "paddingTop": "20px"}}>
                <h3>Share Recipe</h3>
                <div style={{"display": "flex", "gap": "10px", "marginBottom": "10px"}}>
                    <input type="text" placeholder="Username to share with" value={shareUsername}
                        onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}
                        style={{"flex": "1", "padding": "10px", "fontSize": "16px", "border": "1px solid #ccc", "borderRadius": "4px"}}/>
                    <button onClick={lambda { shareWithUser(); }} style={{"padding": "10px 20px", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Share</button>
                    <button onClick={lambda { unshareWithUser(); }} style={{"padding": "10px 20px", "backgroundColor": "#ff9900", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Stop Sharing</button>
                </div>
                {shareError and <p style={{"color": "red"}}>{shareError}</p>}
                {shareSuccess and <p style={{"color": "green"}}>{shareSuccess}</p>}
            </div>
        </div>}
    </>
}
