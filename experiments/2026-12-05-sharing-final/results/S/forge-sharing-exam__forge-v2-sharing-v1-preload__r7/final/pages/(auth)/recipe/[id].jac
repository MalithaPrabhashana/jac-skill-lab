import from "@jac/runtime" { useParams, useNavigate }
import from store {
    Recipe, get_recipe, update_recipe, delete_recipe,
    share_recipe, unshare_recipe
}

def:pub RecipeDetailPage -> JsxPage {
    has recipe: Recipe | None = None;
    has isEditing: bool = False;
    has title: str = "";
    has ingredients: str = "";
    has instructions: str = "";
    has shareUsername: str = "";
    has shareError: str = "";
    has shareSuccess: str = "";
    has generalError: str = "";

    params = useParams();
    recipeId: str = params["id"];
    nav = useNavigate();

    can with [recipeId] entry {
        load();
    }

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

    async def save(e: FormEvent) {
        e.preventDefault();
        if not title.strip() {
            generalError = "Title required";
            return;
        }
        ok: bool = False;
        ok = await update_recipe(recipeId, title, ingredients, instructions);
        if not ok {
            generalError = "Failed to update recipe";
            return;
        }
        generalError = "";
        isEditing = False;
        await load();
    }

    async def remove {
        if not confirm("Are you sure you want to delete this recipe?") { return; }
        ok: bool = False;
        ok = await delete_recipe(recipeId);
        if ok {
            nav("/");
        } else {
            generalError = "Failed to delete recipe";
        }
    }

    async def share(e: FormEvent) {
        e.preventDefault();
        if not shareUsername.strip() {
            shareError = "Username required";
            return;
        }
        ok: bool = False;
        ok = await share_recipe(recipeId, shareUsername);
        if not ok {
            shareError = "Failed to share. User may not exist or is yourself.";
            return;
        }
        shareError = "";
        shareSuccess = "Recipe shared with " + shareUsername + "!";
        shareUsername = "";
    }

    async def unshare(e: FormEvent) {
        e.preventDefault();
        if not shareUsername.strip() {
            shareError = "Username required";
            return;
        }
        ok: bool = False;
        ok = await unshare_recipe(recipeId, shareUsername);
        if not ok {
            shareError = "Failed to stop sharing";
            return;
        }
        shareError = "";
        shareSuccess = "Stopped sharing with " + shareUsername + ".";
        shareUsername = "";
    }

<>{recipe is None and <div><p>Recipe not found</p></div>}
    {recipe is not None and <div>
        {isEditing and <div style={{"maxWidth": "600px"}}>
            <h1>Edit Recipe</h1>
            <form onSubmit={save} style={{"display": "flex", "flexDirection": "column", "gap": "15px"}}>
                <div>
                    <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>Title:</label>
                    <input
                        type="text"
                        value={title}
                        onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                        style={{"width": "100%", "padding": "8px", "boxSizing": "border-box"}}
                    />
                </div>
                <div>
                    <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>Ingredients:</label>
                    <textarea
                        value={ingredients}
                        onChange={lambda (e: ChangeEvent) { ingredients = e.target.value; }}
                        style={{"width": "100%", "padding": "8px", "boxSizing": "border-box", "minHeight": "120px", "fontFamily": "system-ui"}}
                    />
                </div>
                <div>
                    <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>Instructions:</label>
                    <textarea
                        value={instructions}
                        onChange={lambda (e: ChangeEvent) { instructions = e.target.value; }}
                        style={{"width": "100%", "padding": "8px", "boxSizing": "border-box", "minHeight": "150px", "fontFamily": "system-ui"}}
                    />
                </div>
                {generalError and <p style={{"color": "red"}}>{generalError}</p>}
                <div style={{"display": "flex", "gap": "10px"}}>
                    <button type="submit" style={{"padding": "10px 20px", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Save</button>
                    <button type="button" onClick={lambda { isEditing = False; }} style={{"padding": "10px 20px", "backgroundColor": "#ddd", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Cancel</button>
                </div>
            </form>
        </div>}
        {not isEditing and <div>
            <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start", "marginBottom": "20px"}}>
                <div>
                    <h1 style={{"margin": "0 0 10px 0"}}>{title}</h1>
                </div>
                <div style={{"display": "flex", "gap": "10px"}}>
                    <button onClick={lambda { isEditing = True; }} style={{"padding": "8px 15px", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Edit</button>
                    <button onClick={lambda { remove(); }} style={{"padding": "8px 15px", "backgroundColor": "#cc0000", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Delete</button>
                </div>
            </div>

            <div style={{"display": "grid", "gridTemplateColumns": "1fr 1fr", "gap": "20px", "marginBottom": "30px"}}>
                <div>
                    <h2>Ingredients</h2>
                    <div style={{"whiteSpace": "pre-wrap", "lineHeight": "1.6"}}>
                        {ingredients}
                    </div>
                </div>
                <div>
                    <h2>Instructions</h2>
                    <div style={{"whiteSpace": "pre-wrap", "lineHeight": "1.6"}}>
                        {instructions}
                    </div>
                </div>
            </div>

            {generalError and <p style={{"color": "red"}}>{generalError}</p>}

            <div style={{"borderTop": "1px solid #ddd", "paddingTop": "20px", "marginTop": "20px"}}>
                <h2>Share Recipe</h2>
                <form onSubmit={share} style={{"display": "flex", "gap": "10px", "marginBottom": "10px"}}>
                    <input
                        type="text"
                        placeholder="Username to share with"
                        value={shareUsername}
                        onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}
                        style={{"flex": "1", "padding": "8px", "boxSizing": "border-box"}}
                    />
                    <button type="submit" style={{"padding": "8px 15px", "backgroundColor": "#00aa00", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Share</button>
                </form>

                <form onSubmit={unshare} style={{"display": "flex", "gap": "10px"}}>
                    <input
                        type="text"
                        placeholder="Username to stop sharing with"
                        value={shareUsername}
                        onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}
                        style={{"flex": "1", "padding": "8px", "boxSizing": "border-box"}}
                    />
                    <button type="submit" style={{"padding": "8px 15px", "backgroundColor": "#aa0000", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Stop Sharing</button>
                </form>

                {shareError and <p style={{"color": "red", "marginTop": "10px"}}>{shareError}</p>}
                {shareSuccess and <p style={{"color": "green", "marginTop": "10px"}}>{shareSuccess}</p>}
            </div>
        </div>}
    </div>}</>
}
