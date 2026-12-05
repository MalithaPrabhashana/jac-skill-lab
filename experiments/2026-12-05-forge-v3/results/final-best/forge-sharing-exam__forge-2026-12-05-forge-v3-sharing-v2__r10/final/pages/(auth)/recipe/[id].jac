import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Recipe, get_recipe, update_recipe, delete_recipe, share_recipe, unshare_recipe }

def:pub RecipePage -> JsxPage {
    has recipe: Recipe | None = None,
        isEditing: bool = False,
        title: str = "",
        ingredients: str = "",
        instructions: str = "",
        shareUsername: str = "",
        shareError: str = "",
        shareSuccess: str = "",
        isOwner: bool = False;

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
            isOwner = True;
        }
    }

    async def saveEdit {
        updated: Recipe | None = None;
        updated = await update_recipe(recipeId, title, ingredients, instructions);
        if updated is None {
            shareError = "Failed to update recipe";
            return;
        }
        isEditing = False;
        await load();
    }

    async def deleteRecipe {
        if confirm("Are you sure you want to delete this recipe?") {
            await delete_recipe(recipeId);
            nav("/");
        }
    }

    async def doShare {
        if not shareUsername.strip() {
            shareError = "Enter a username";
            return;
        }
        ok: bool = False;
        ok = await share_recipe(recipeId, shareUsername);
        if not ok {
            shareError = "Could not share with that user";
            return;
        }
        shareError = "";
        shareSuccess = "Shared with " + shareUsername;
        shareUsername = "";
    }

    async def doUnshare {
        if not shareUsername.strip() {
            shareError = "Enter a username";
            return;
        }
        ok: bool = False;
        ok = await unshare_recipe(recipeId, shareUsername);
        if not ok {
            shareError = "Could not unshare with that user";
            return;
        }
        shareError = "";
        shareSuccess = "Stopped sharing with " + shareUsername;
        shareUsername = "";
    }

    <div style={{"padding": "2rem"}}>
        <Link to="/">← Back</Link>

        {recipe is None and <p>Recipe not found</p>}

        {recipe is not None and <div>
            {not isEditing and <div>
                <h1>{recipe.title}</h1>

                <h3>Ingredients</h3>
                <p style={{"whiteSpace": "preWrap"}}>{recipe.ingredients}</p>

                <h3>Instructions</h3>
                <p style={{"whiteSpace": "preWrap"}}>{recipe.instructions}</p>

                {isOwner and <div style={{"marginTop": "2rem", "borderTop": "1px solid #ddd", "paddingTop": "2rem"}}>
                    <button onClick={lambda { isEditing = True; }} style={{"marginRight": "0.5rem"}}>Edit</button>
                    <button onClick={lambda { deleteRecipe(); }} style={{"marginRight": "0.5rem", "backgroundColor": "#ff4444", "color": "white"}}>Delete</button>
                </div>}

                {isOwner and <div style={{"marginTop": "2rem", "padding": "1rem", "backgroundColor": "#f9f9f9", "borderRadius": "4px"}}>
                    <h3>Share Recipe</h3>
                    <div style={{"display": "flex", "gap": "0.5rem"}}>
                        <input placeholder="Username to share with" value={shareUsername}
                            onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}
                            style={{"flex": "1", "padding": "0.5rem"}}/>
                        <button onClick={lambda { doShare(); }} style={{"backgroundColor": "#4CAF50", "color": "white", "padding": "0.5rem 1rem"}}>Share</button>
                        <button onClick={lambda { doUnshare(); }} style={{"backgroundColor": "#ff9800", "color": "white", "padding": "0.5rem 1rem"}}>Unshare</button>
                    </div>
                    {shareError and <p style={{"color": "red", "marginTop": "0.5rem"}}>{shareError}</p>}
                    {shareSuccess and <p style={{"color": "green", "marginTop": "0.5rem"}}>{shareSuccess}</p>}
                </div>}
            </div>}

            {isEditing and <form onSubmit={lambda (e: FormEvent) { e.preventDefault(); saveEdit(); }} style={{"padding": "1rem", "border": "1px solid #ccc"}}>
                <div>
                    <input placeholder="Recipe title" value={title}
                        onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                        style={{"width": "100%", "marginBottom": "0.5rem", "padding": "0.5rem"}}/>
                </div>
                <div>
                    <textarea placeholder="Ingredients" value={ingredients}
                        onChange={lambda (e: ChangeEvent) { ingredients = e.target.value; }}
                        style={{"width": "100%", "height": "80px", "marginBottom": "0.5rem", "padding": "0.5rem"}}/>
                </div>
                <div>
                    <textarea placeholder="Instructions" value={instructions}
                        onChange={lambda (e: ChangeEvent) { instructions = e.target.value; }}
                        style={{"width": "100%", "height": "120px", "marginBottom": "0.5rem", "padding": "0.5rem"}}/>
                </div>
                <div>
                    <button type="submit" style={{"marginRight": "0.5rem"}}>Save</button>
                    <button type="button" onClick={lambda { isEditing = False; }}>Cancel</button>
                </div>
            </form>}
        </div>}
    </div>
}
