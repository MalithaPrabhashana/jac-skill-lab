import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Recipe, get_recipe, update_recipe, delete_recipe, share_recipe, unshare_recipe }

def:pub RecipeDetailPage -> JsxPage {
    has recipe: Recipe | None = None;
    has username: str = "";
    has isOwner: bool = False;
    has isEditing: bool = False;
    has editTitle: str = "";
    has editIngredients: str = "";
    has editInstructions: str = "";
    has shareUsername: str = "";
    has error: str = "";
    has success: str = "";

    params = useParams();
    recipeId: str = params["id"];
    nav = useNavigate();

    can with [recipeId] entry {
        # Get username from localStorage
        u: str = localStorage.getItem("username") or "";
        username = u;
        load();
    }

    async def load {
        if not username { nav("/login"); return; }
        r: Recipe | None = None;
        r = await get_recipe(recipeId, username);
        recipe = r;
        if recipe is not None {
            isOwner = recipe.owner == username;
            editTitle = recipe.title;
            editIngredients = recipe.ingredients;
            editInstructions = recipe.instructions;
        }
    }

    async def saveEdits {
        if not editTitle.strip() or not editIngredients.strip() or not editInstructions.strip() {
            error = "All fields are required";
            return;
        }
        updated: Recipe | None = None;
        updated = await update_recipe(recipeId, username, editTitle, editIngredients, editInstructions);
        if updated is None {
            error = "Failed to update recipe";
            return;
        }
        error = "";
        success = "Recipe updated!";
        isEditing = False;
        await load();
    }

    async def deleteRecipe {
        ok: bool = False;
        ok = await delete_recipe(recipeId, username);
        if not ok {
            error = "Failed to delete recipe";
            return;
        }
        nav("/");
    }

    async def doShare {
        if not shareUsername.strip() {
            error = "Enter a username";
            return;
        }
        ok: bool = False;
        ok = await share_recipe(recipeId, username, shareUsername.strip());
        if not ok {
            error = "Failed to share";
            return;
        }
        error = "";
        success = "Recipe shared!";
        shareUsername = "";
        await load();
    }

    async def doUnshare(user: str) {
        ok: bool = False;
        ok = await unshare_recipe(recipeId, username, user);
        if not ok {
            error = "Failed to unshare";
            return;
        }
        success = "Recipe unshared!";
        await load();
    }

    <div>
    {recipe is None and <div><p>Recipe not found</p><Link to="/">Back to list</Link></div>}
    {recipe is not None and <div>
        <Link to="/" style={{"color": "#2196F3", "textDecoration": "none", "marginBottom": "20px", "display": "inline-block"}}>← Back to recipes</Link>

        {not isEditing and <div>
            <div style={{"backgroundColor": "#f9f9f9", "padding": "20px", "borderRadius": "8px", "marginBottom": "20px"}}>
                <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start"}}>
                    <div>
                        <h1 style={{"margin": "0 0 5px 0"}}>{recipe.title}</h1>
                        <p style={{"color": "#666", "margin": "0"}}>By {recipe.owner}</p>
                    </div>
                    {isOwner and <button
                        onClick={lambda { isEditing = True; }}
                        style={{"padding": "8px 16px", "backgroundColor": "#2196F3", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}
                    >Edit</button>}
                </div>
            </div>

            <div style={{"marginBottom": "20px"}}>
                <h2>Ingredients</h2>
                <div style={{"backgroundColor": "#f0f7ff", "padding": "15px", "borderRadius": "8px", "whiteSpace": "pre-wrap"}}>
                    {recipe.ingredients}
                </div>
            </div>

            <div style={{"marginBottom": "20px"}}>
                <h2>Instructions</h2>
                <div style={{"backgroundColor": "#f0f7ff", "padding": "15px", "borderRadius": "8px", "whiteSpace": "pre-wrap"}}>
                    {recipe.instructions}
                </div>
            </div>

            {isOwner and <div style={{"marginTop": "30px", "borderTop": "1px solid #ddd", "paddingTop": "20px"}}>
                <h2>Share Recipe</h2>
                <div style={{"marginBottom": "15px"}}>
                    <div style={{"display": "flex", "gap": "10px", "marginBottom": "15px"}}>
                        <input
                            placeholder="Username to share with"
                            value={shareUsername}
                            onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}
                            style={{"flex": "1", "padding": "10px", "border": "1px solid #ddd", "borderRadius": "4px"}}
                        />
                        <button
                            onClick={lambda { doShare(); }}
                            style={{"padding": "10px 20px", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}
                        >Share</button>
                    </div>
                    {error and <p style={{"color": "#d32f2f"}}>{error}</p>}
                    {success and <p style={{"color": "#4CAF50"}}>{success}</p>}
                </div>

                {len(recipe.shared_with) > 0 and <div>
                    <h3>Shared with:</h3>
                    <ul style={{"margin": "10px 0", "paddingLeft": "20px"}}>
                        {[
                            <li key={user} style={{"marginBottom": "8px"}}>
                                <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                                    <span>{user}</span>
                                    <button
                                        onClick={lambda { doUnshare(user); }}
                                        style={{"padding": "4px 12px", "backgroundColor": "#f44336", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "12px"}}
                                    >Unshare</button>
                                </div>
                            </li>
                            for user in recipe.shared_with
                        ]}
                    </ul>
                </div>}

                <button
                    onClick={lambda { deleteRecipe(); }}
                    style={{"marginTop": "20px", "padding": "10px 20px", "backgroundColor": "#f44336", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}
                >Delete Recipe</button>
            </div>}
        </div>}

        {isEditing and <div style={{"backgroundColor": "#f9f9f9", "padding": "20px", "borderRadius": "8px"}}>
            <h2>Edit Recipe</h2>
            <div style={{"marginBottom": "15px"}}>
                <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>Title</label>
                <input
                    value={editTitle}
                    onChange={lambda (e: ChangeEvent) { editTitle = e.target.value; }}
                    style={{"width": "100%", "padding": "10px", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box"}}
                />
            </div>
            <div style={{"marginBottom": "15px"}}>
                <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>Ingredients</label>
                <textarea
                    value={editIngredients}
                    onChange={lambda (e: ChangeEvent) { editIngredients = e.target.value; }}
                    style={{"width": "100%", "padding": "10px", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box", "minHeight": "100px", "fontFamily": "system-ui"}}
                />
            </div>
            <div style={{"marginBottom": "15px"}}>
                <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>Instructions</label>
                <textarea
                    value={editInstructions}
                    onChange={lambda (e: ChangeEvent) { editInstructions = e.target.value; }}
                    style={{"width": "100%", "padding": "10px", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box", "minHeight": "100px", "fontFamily": "system-ui"}}
                />
            </div>
            {error and <p style={{"color": "#d32f2f"}}>{error}</p>}
            <div style={{"display": "flex", "gap": "10px"}}>
                <button
                    onClick={lambda { saveEdits(); }}
                    style={{"padding": "10px 20px", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}
                >Save</button>
                <button
                    onClick={lambda { isEditing = False; }}
                    style={{"padding": "10px 20px", "backgroundColor": "#999", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}
                >Cancel</button>
            </div>
        </div>}
    </div>}
    </div>
}
