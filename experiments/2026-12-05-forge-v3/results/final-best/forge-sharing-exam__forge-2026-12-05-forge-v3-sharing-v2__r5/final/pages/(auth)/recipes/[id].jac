import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Recipe, get_recipe, update_recipe, delete_recipe, share_recipe, unshare_recipe }

def:pub RecipePage -> JsxPage {
    has recipe: Recipe | None = None,
        title: str = "",
        ingredients: str = "",
        instructions: str = "",
        shareUsername: str = "",
        error: str = "",
        success: str = "",
        isEditing: bool = False;

    params = useParams();
    recipeId: str = params["id"];
    nav = useNavigate();

    can with [recipeId] entry { load(); }

    async def load {
        recipe = await get_recipe(recipeId);
        if recipe is not None {
            title = recipe.title;
            ingredients = "\n".join(recipe.ingredients);
            instructions = recipe.instructions;
        }
    }

    async def saveChanges(e: FormEvent) {
        e.preventDefault();
        if not title.strip() {
            error = "Title is required";
            return;
        }
        ing_list: list[str] = [i.strip() for i in ingredients.split("\n") if i.strip()];
        if len(ing_list) == 0 {
            error = "Add at least one ingredient";
            return;
        }
        ok: bool = False;
        ok = await update_recipe(recipeId, title, ing_list, instructions);
        if not ok {
            error = "Failed to update recipe";
            return;
        }
        error = "";
        success = "Recipe updated!";
        isEditing = False;
        await load();
    }

    async def deleteRecipe(e: FormEvent) {
        e.preventDefault();
        ok: bool = False;
        ok = await delete_recipe(recipeId);
        if not ok {
            error = "Failed to delete recipe";
            return;
        }
        nav("/");
    }

    async def doShare(e: FormEvent) {
        e.preventDefault();
        if not shareUsername.strip() {
            error = "Enter a username";
            return;
        }
        ok: bool = False;
        ok = await share_recipe(recipeId, shareUsername);
        if not ok {
            error = "Could not share - user not found or invalid";
            return;
        }
        error = "";
        success = "Recipe shared!";
        shareUsername = "";
    }

    <div className="container">
        {recipe is None and <div className="not-found">
            <p>Recipe not found</p>
            <Link to="/">Back to recipes</Link>
        </div>}

        {recipe is not None and <div>
            <Link to="/" className="back-link">← Back</Link>

            <div className="card">
                {success and <p className="success-message">{success}</p>}
                {error and <p className="error-message">{error}</p>}

                {not isEditing and <div>
                    <div className="recipe-header">
                        <h1>{recipe.title}</h1>
                        <button onClick={lambda { isEditing = True; error = ""; success = ""; }} className="btn btn-primary">
                            Edit
                        </button>
                    </div>

                    <div className="recipe-section">
                        <h3>Ingredients</h3>
                        <ul>
                            {[<li key={i}>{recipe.ingredients[i]}</li> for i in range(len(recipe.ingredients))]}
                        </ul>
                    </div>

                    <div className="recipe-section">
                        <h3>Instructions</h3>
                        <p className="instructions">{recipe.instructions}</p>
                    </div>
                </div>}

                {isEditing and <form onSubmit={saveChanges}>
                    <input
                        placeholder="Recipe Title"
                        value={title}
                        onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                        className="form-input"/>
                    <textarea
                        placeholder="Ingredients (one per line)"
                        value={ingredients}
                        onChange={lambda (e: ChangeEvent) { ingredients = e.target.value; }}
                        className="form-textarea"/>
                    <textarea
                        placeholder="Instructions"
                        value={instructions}
                        onChange={lambda (e: ChangeEvent) { instructions = e.target.value; }}
                        className="form-textarea"/>
                    <div className="button-group">
                        <button type="submit" className="btn btn-success">Save</button>
                        <button type="button" onClick={lambda { isEditing = False; error = ""; success = ""; }} className="btn btn-secondary">
                            Cancel
                        </button>
                    </div>
                </form>}
            </div>

            <div className="card">
                <h3>Share Recipe</h3>
                <form onSubmit={doShare} className="share-form">
                    <input
                        placeholder="Username to share with"
                        value={shareUsername}
                        onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}
                        className="form-input"/>
                    <button type="submit" className="btn btn-purple">Share</button>
                </form>
                <p className="help-text">💡 Share this recipe by entering another user's username above</p>
            </div>

            <div className="card danger-zone">
                <h3>Danger Zone</h3>
                <form onSubmit={deleteRecipe}>
                    <button type="submit" className="btn btn-danger">Delete Recipe</button>
                </form>
            </div>
        </div>}
    </div>
}
