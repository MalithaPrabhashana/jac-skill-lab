import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Recipe, get_any_recipe, can_edit_recipe, update_recipe, delete_recipe, share_recipe, unshare_recipe }

def:pub RecipePage -> JsxPage {
    has recipe: Recipe | None = None;
    has title: str = "";
    has ingredients: str = "";
    has instructions: str = "";
    has isEditing: bool = False;
    has canEdit: bool = False;
    has error: str = "";
    has shareUsername: str = "";
    has shareError: str = "";

    params = useParams();
    recipeId: str = params["id"];
    nav = useNavigate();

    can with [recipeId] entry { load(); }

    async def load {
        recipe = await get_any_recipe(recipeId);
        canEdit = await can_edit_recipe(recipeId);
        if recipe is not None {
            title = recipe.title;
            ingredients = recipe.ingredients;
            instructions = recipe.instructions;
        }
    }

    async def save {
        ok: bool = False;
        ok = await update_recipe(recipeId, title, ingredients, instructions);
        if not ok {
            error = "Failed to save recipe";
            return;
        }
        error = "";
        isEditing = False;
        await load();
    }

    async def remove {
        ok: bool = False;
        ok = await delete_recipe(recipeId);
        if not ok {
            error = "Failed to delete recipe";
            return;
        }
        nav("/");
    }

    async def share {
        ok: bool = False;
        ok = await share_recipe(recipeId, shareUsername);
        if not ok {
            shareError = "Failed to share (user not found or already shared)";
            return;
        }
        shareError = "";
        shareUsername = "";
        await load();
    }

    async def unshare(username: str) {
        ok: bool = False;
        ok = await unshare_recipe(recipeId, username);
        if not ok {
            error = "Failed to unshare recipe";
            return;
        }
        await load();
    }

    <div>
        <Link to="/">← Back</Link>
        {recipe and <div>
            {isEditing and <div>
                <h2>Edit Recipe</h2>
                <div>
                    <label>Title:</label>
                    <input value={title}
                        onChange={lambda (e: ChangeEvent) { title = e.target.value; }}/>
                    <label>Ingredients:</label>
                    <textarea value={ingredients}
                        onChange={lambda (e: ChangeEvent) { ingredients = e.target.value; }}/>
                    <label>Instructions:</label>
                    <textarea value={instructions}
                        onChange={lambda (e: ChangeEvent) { instructions = e.target.value; }}/>
                    <div>
                        <button onClick={lambda { save(); }}>Save</button>
                        <button onClick={lambda { isEditing = False; }}>Cancel</button>
                    </div>
                </div>
            </div>}
            {not isEditing and <div>
                <h1>{recipe.title}</h1>
                <div>
                    <h3>Ingredients</h3>
                    <pre>{recipe.ingredients}</pre>
                </div>
                <div>
                    <h3>Instructions</h3>
                    <div>{recipe.instructions}</div>
                </div>
                {canEdit and <div>
                    <button onClick={lambda { isEditing = True; }}>Edit</button>
                    <button onClick={lambda { remove(); }}>Delete</button>
                </div>}
            </div>}

            {canEdit and <div>
                <h3>Share Recipe</h3>
                <div>
                    <input placeholder="Username to share with" value={shareUsername}
                        onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}/>
                    <button onClick={lambda { share(); }}>Share</button>
                </div>
                {shareError and <p>{shareError}</p>}
                {recipe.shared_with and len(recipe.shared_with) > 0 and <div>
                    <h4>Shared with:</h4>
                    <ul>
                        {[
                            <li key={u}>
                                <span>{u}</span>
                                <button onClick={lambda { unshare(u); }}>Unshare</button>
                            </li>
                            for u in recipe.shared_with
                        ]}
                    </ul>
                </div>}
            </div>}

            {error and <p>{error}</p>}
        </div>}
        {not recipe and <p>Loading recipe...</p>}
    </div>
}
