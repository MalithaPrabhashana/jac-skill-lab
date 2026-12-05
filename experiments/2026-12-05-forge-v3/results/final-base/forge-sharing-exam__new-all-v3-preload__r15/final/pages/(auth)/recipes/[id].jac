import from "@jac/runtime" { Link, useParams, useNavigate, useLocation }
import from store { Recipe, get_recipe, update_recipe, delete_recipe, share_recipe, unshare_recipe, get_sharing_info }

def:pub RecipeDetailPage -> JsxPage {
    has recipe: Recipe | None = None,
        username: str = "",
        recipeId: str = "",
        editMode: bool = False,
        editTitle: str = "",
        editIngredients: str = "",
        editInstructions: str = "",
        sharedWith: list[str] = [],
        shareUsername: str = "",
        error: str = "",
        successMsg: str = "";

    params = useParams();
    nav = useNavigate();

    can with entry {
        recipeId = params["id"];
        load();
    }

    can with [recipeId] entry { load(); }

    async def load {
        u: str = "";
        u = localStorage.getItem("jac_username") or "";
        username = u;
        if not username {
            nav("/login");
            return;
        }

        r: Recipe | None = None;
        r = await get_recipe(recipeId);
        recipe = r;

        if recipe is not None {
            editTitle = recipe.title;
            ing_text: str = ", ".join(recipe.ingredients);
            editIngredients = ing_text;
            editInstructions = recipe.instructions;
            shares: list[str] = [];
            shares = await get_sharing_info(recipeId);
            sharedWith = shares;
        }
    }

    async def saveRecipe {
        if not editTitle.strip() or not editInstructions.strip() {
            error = "Title and instructions required";
            return;
        }

        ingredients: list[str] = [];
        if editIngredients.strip() {
            ing_text: str = editIngredients;
            ingredients = ing_text.split(",");
            ingredients = [i.strip() for i in ingredients];
        }

        updated: Recipe | None = None;
        updated = await update_recipe(recipeId, username, editTitle, ingredients, editInstructions);
        if updated is None {
            error = "Failed to update recipe";
            return;
        }

        recipe = updated;
        editMode = False;
        error = "";
        successMsg = "Recipe saved!";
        await load();
    }

    async def deleteThis {
        ok: bool = False;
        ok = await delete_recipe(recipeId, username);
        if not ok {
            error = "Failed to delete recipe";
            return;
        }
        nav("/");
    }

    async def addShare {
        if not shareUsername.strip() {
            error = "Enter a username";
            return;
        }
        ok: bool = False;
        ok = await share_recipe(recipeId, username, shareUsername);
        if not ok {
            error = "Failed to share recipe";
            return;
        }
        error = "";
        shareUsername = "";
        successMsg = "Recipe shared with " + shareUsername;
        await load();
    }

    async def removeShare(removeUser: str) {
        ok: bool = False;
        ok = await unshare_recipe(recipeId, username, removeUser);
        if not ok {
            error = "Failed to unshare";
            return;
        }
        error = "";
        successMsg = "Stopped sharing with " + removeUser;
        await load();
    }

    <div>
        {recipe is None and <p>Recipe not found or access denied.</p>}

        {recipe is not None and <div>
            <Link to="/">← Back to Recipes</Link>

            {recipe.owner != username and <div>
                <p>📌 This recipe is shared with you by <strong>{recipe.owner}</strong></p>
            </div>}

            <div>
                {not editMode and <div>
                    <h1>{recipe.title}</h1>

                    <div>
                        <h3>Ingredients</h3>
                        {len(recipe.ingredients) == 0 and <p>No ingredients listed</p>}
                        {len(recipe.ingredients) > 0 and <ul>
                            {[
                                <li key={ing}>{ing}</li>
                                for ing in recipe.ingredients
                            ]}
                        </ul>}
                    </div>

                    <div>
                        <h3>Instructions</h3>
                        <p>{recipe.instructions}</p>
                    </div>

                    {recipe.owner == username and <div>
                        <button onClick={lambda { editMode = True; }}>✏️ Edit</button>
                        <button onClick={lambda { deleteThis(); }}>🗑️ Delete</button>
                    </div>}
                </div>}

                {editMode and <div>
                    <form onSubmit={lambda (e: FormEvent) { e.preventDefault(); saveRecipe(); }}>
                        <input
                            placeholder="Recipe title"
                            value={editTitle}
                            onChange={lambda (e: ChangeEvent) { editTitle = e.target.value; }}/>

                        <input
                            placeholder="Ingredients (comma-separated)"
                            value={editIngredients}
                            onChange={lambda (e: ChangeEvent) { editIngredients = e.target.value; }}/>

                        <textarea
                            placeholder="Instructions"
                            value={editInstructions}
                            onChange={lambda (e: ChangeEvent) { editInstructions = e.target.value; }}></textarea>

                        <button type="submit">💾 Save</button>
                        <button type="button" onClick={lambda { editMode = False; }}>Cancel</button>
                    </form>
                </div>}
            </div>

            {recipe.owner == username and <div>
                <h2>Share Recipe</h2>

                <div>
                    <p>Shared with:</p>
                    {len(sharedWith) == 0 and <p>Not shared yet</p>}
                    {len(sharedWith) > 0 and <div>
                        {[
                            <div key={user}>
                                <span>{user}</span>
                                <button onClick={lambda { removeShare(user); }}>×</button>
                            </div>
                            for user in sharedWith
                        ]}
                    </div>}
                </div>

                <div>
                    <input
                        placeholder="Username to share with"
                        value={shareUsername}
                        onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}/>
                    <button onClick={lambda { addShare(); }}>Share</button>
                </div>
            </div>}
        </div>}

        {error and <p>{error}</p>}
        {successMsg and <p>{successMsg}</p>}
    </div>
}
