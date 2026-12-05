import from "@jac/runtime" { Link, useNavigate, useParams }
import from store { Recipe, get_recipe, update_recipe, delete_recipe }
import from sharing { share_recipe, unshare_recipe }

def:pub RecipeDetail -> JsxPage {
    has recipe: Recipe | None = None,
        isEditing: bool = False,
        title: str = "",
        ingredients: str = "",
        instructions: str = "",
        shareUsername: str = "",
        error: str = "",
        successMsg: str = "";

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
            isEditing = False;
            error = "";
            successMsg = "";
        }
    }

    async def save_changes(e: FormEvent) {
        e.preventDefault();
        error = "";
        successMsg = "";

        if not title.strip() or not ingredients.strip() or not instructions.strip() {
            error = "All fields are required";
            return;
        }

        ok: bool = False;
        ok = await update_recipe(recipeId, title, ingredients, instructions);

        if ok {
            successMsg = "Recipe updated";
            isEditing = False;
            await load();
        } else {
            error = "Failed to update recipe";
        }
    }

    async def delete_it {
        if confirm("Delete this recipe?") {
            ok: bool = False;
            ok = await delete_recipe(recipeId);
            if ok { nav("/"); }
        }
    }

    async def handle_share(e: FormEvent) {
        e.preventDefault();
        error = "";
        successMsg = "";

        if not shareUsername.strip() {
            error = "Enter a username";
            return;
        }

        ok: bool = False;
        ok = await share_recipe(recipeId, shareUsername);

        if ok {
            successMsg = "Recipe shared with " + shareUsername;
            shareUsername = "";
        } else {
            error = "Failed to share. User not found or already has access.";
        }
    }

    async def handle_unshare(e: FormEvent) {
        e.preventDefault();
        error = "";
        successMsg = "";

        if not shareUsername.strip() {
            error = "Enter a username";
            return;
        }

        ok: bool = False;
        ok = await unshare_recipe(recipeId, shareUsername);

        if ok {
            successMsg = "Stopped sharing with " + shareUsername;
            shareUsername = "";
        } else {
            error = "Failed to unshare.";
        }
    }

    <div style={{"padding": "2rem"}}>
        {recipe is None and <p>Recipe not found</p>}
        {recipe is not None and <div style={{"maxWidth": "calc(100% - 4rem)", "margin": "0 auto"}}>
        <Link to="/" style={{"textDecoration": "none", "color": "#0066cc"}}>&lt; Back</Link>

        {<div>
            {not isEditing and <div>
                <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center", "marginBottom": "2rem"}}>
                    <h1>{recipe.title}</h1>
                    <div style={{"display": "flex", "gap": "0.5rem"}}>
                        <button onClick={lambda { isEditing = True; }} style={{"padding": "0.5rem 1rem", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "0.25rem", "cursor": "pointer"}}>Edit</button>
                        <button onClick={lambda { delete_it(); }} style={{"padding": "0.5rem 1rem", "backgroundColor": "#dc3545", "color": "white", "border": "none", "borderRadius": "0.25rem", "cursor": "pointer"}}>Delete</button>
                    </div>
                </div>

                <div style={{"marginBottom": "2rem"}}>
                    <h2 style={{"fontSize": "1.1rem", "marginBottom": "0.5rem"}}>Ingredients</h2>
                    <pre style={{"backgroundColor": "#f5f5f5", "padding": "1rem", "borderRadius": "0.25rem", "whiteSpace": "pre-wrap", "fontFamily": "monospace"}}>{recipe.ingredients}</pre>
                </div>

                <div style={{"marginBottom": "2rem"}}>
                    <h2 style={{"fontSize": "1.1rem", "marginBottom": "0.5rem"}}>Instructions</h2>
                    <pre style={{"backgroundColor": "#f5f5f5", "padding": "1rem", "borderRadius": "0.25rem", "whiteSpace": "pre-wrap", "fontFamily": "monospace"}}>{recipe.instructions}</pre>
                </div>
            </div>}

            {isEditing and <form onSubmit={save_changes}>
                <div style={{"marginBottom": "1.5rem"}}>
                    <label style={{"display": "block", "marginBottom": "0.5rem", "fontWeight": "bold"}}>Title</label>
                    <input type="text" value={title}
                        onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                        style={{"width": "100%", "padding": "0.5rem", "border": "1px solid #ddd", "borderRadius": "0.25rem", "boxSizing": "border-box"}}/>
                </div>

                <div style={{"marginBottom": "1.5rem"}}>
                    <label style={{"display": "block", "marginBottom": "0.5rem", "fontWeight": "bold"}}>Ingredients</label>
                    <textarea value={ingredients}
                        onChange={lambda (e: ChangeEvent) { ingredients = e.target.value; }}
                        style={{"width": "100%", "padding": "0.5rem", "border": "1px solid #ddd", "borderRadius": "0.25rem", "minHeight": "150px", "fontFamily": "monospace", "boxSizing": "border-box"}}></textarea>
                </div>

                <div style={{"marginBottom": "1.5rem"}}>
                    <label style={{"display": "block", "marginBottom": "0.5rem", "fontWeight": "bold"}}>Instructions</label>
                    <textarea value={instructions}
                        onChange={lambda (e: ChangeEvent) { instructions = e.target.value; }}
                        style={{"width": "100%", "padding": "0.5rem", "border": "1px solid #ddd", "borderRadius": "0.25rem", "minHeight": "150px", "fontFamily": "monospace", "boxSizing": "border-box"}}></textarea>
                </div>

                {error and <p style={{"color": "red", "marginBottom": "1rem"}}>{error}</p>}

                <div style={{"display": "flex", "gap": "1rem"}}>
                    <button type="submit" style={{"padding": "0.5rem 1.5rem", "backgroundColor": "#28a745", "color": "white", "border": "none", "borderRadius": "0.25rem", "cursor": "pointer"}}>Save</button>
                    <button type="button" onClick={lambda { isEditing = False; }} style={{"padding": "0.5rem 1.5rem", "border": "1px solid #ddd", "backgroundColor": "white", "borderRadius": "0.25rem", "cursor": "pointer"}}>Cancel</button>
                </div>
            </form>}
        </div>}

        <div style={{"marginTop": "3rem", "paddingTop": "2rem", "borderTop": "1px solid #ddd"}}>
            <h2 style={{"fontSize": "1.1rem", "marginBottom": "1rem"}}>Share Recipe</h2>
            <form onSubmit={handle_share} style={{"display": "flex", "gap": "0.5rem", "marginBottom": "1rem"}}>
                <input type="text" placeholder="Username to share with" value={shareUsername}
                    onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}
                    style={{"flex": "1", "padding": "0.5rem", "border": "1px solid #ddd", "borderRadius": "0.25rem"}}/>
                <button type="submit" style={{"padding": "0.5rem 1rem", "backgroundColor": "#17a2b8", "color": "white", "border": "none", "borderRadius": "0.25rem", "cursor": "pointer"}}>Share</button>
            </form>

            <form onSubmit={handle_unshare} style={{"display": "flex", "gap": "0.5rem"}}>
                <input type="text" placeholder="Username to stop sharing with" value={shareUsername}
                    onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}
                    style={{"flex": "1", "padding": "0.5rem", "border": "1px solid #ddd", "borderRadius": "0.25rem"}}/>
                <button type="submit" style={{"padding": "0.5rem 1rem", "backgroundColor": "#6c757d", "color": "white", "border": "none", "borderRadius": "0.25rem", "cursor": "pointer"}}>Unshare</button>
            </form>

            {error and <p style={{"color": "red", "marginTop": "1rem"}}>{error}</p>}
            {successMsg and <p style={{"color": "green", "marginTop": "1rem"}}>{successMsg}</p>}
        </div>
        </div>}
    </div>
}
