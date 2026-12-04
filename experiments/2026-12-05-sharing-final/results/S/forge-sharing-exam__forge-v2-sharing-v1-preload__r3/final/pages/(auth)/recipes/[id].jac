import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Recipe, get_recipe, update_recipe, delete_recipe }

def:pub RecipePage -> JsxPage {
    has recipe: Recipe | None = None,
        isEditing: bool = False,
        title: str = "",
        ingredients: str = "",
        instructions: str = "",
        error: str = "",
        success: str = "";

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
    }

    async def saveRecipe {
        if not title.strip() or not ingredients.strip() or not instructions.strip() {
            error = "All fields are required";
            return;
        }
        ok: bool = False;
        ok = await update_recipe(recipeId, title, ingredients, instructions);
        if not ok {
            error = "Failed to save recipe";
            return;
        }
        error = "";
        success = "Recipe saved!";
        isEditing = False;
        await load();
    }

    async def deleteThis {
        if not confirm("Delete this recipe?") { return; }
        ok: bool = False;
        ok = await delete_recipe(recipeId);
        if ok { nav("/"); }
        else { error = "Failed to delete recipe"; }
    }

    <div class="page">
        {recipe is None and <p>Recipe not found</p>}
        {recipe is not None and <>
        <Link to="/" class="back-link">← Back to Recipes</Link>

        {success and <div class="success">{success}</div>}
        {error and <div class="error-box">{error}</div>}

        {isEditing and <form class="recipe-form">
            <input class="input" placeholder="Recipe title" value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}/>
            <textarea class="textarea" placeholder="Ingredients (one per line)" value={ingredients}
                onChange={lambda (e: ChangeEvent) { ingredients = e.target.value; }}/>
            <textarea class="textarea" placeholder="Instructions" value={instructions}
                onChange={lambda (e: ChangeEvent) { instructions = e.target.value; }}/>
            <div class="button-group">
                <button class="btn btn-primary" type="button" onClick={lambda { saveRecipe(); }}>Save</button>
                <button class="btn btn-secondary" type="button" onClick={lambda { isEditing = False; error = ""; }}>Cancel</button>
            </div>
        </form>}

        {not isEditing and <div class="recipe-view">
            <div class="recipe-header">
                <h1>{recipe.title}</h1>
                <div class="recipe-actions">
                    <button class="btn btn-secondary" onClick={lambda { isEditing = True; }}>Edit</button>
                    <button class="btn btn-danger" onClick={lambda { deleteThis(); }}>Delete</button>
                </div>
            </div>

            <div class="recipe-content">
                <section>
                    <h2>Ingredients</h2>
                    <pre>{recipe.ingredients}</pre>
                </section>
                <section>
                    <h2>Instructions</h2>
                    <pre>{recipe.instructions}</pre>
                </section>
            </div>
        </div>}
        </>}
        <style>{"""
        .page { padding: 0; }
        .back-link { display: inline-block; margin-bottom: 2rem; color: #667eea; text-decoration: none; cursor: pointer; }
        .back-link:hover { text-decoration: underline; }
        .success { background: #d4edda; color: #155724; padding: 1rem; border-radius: 4px; margin-bottom: 1.5rem; }
        .error-box { background: #f8d7da; color: #721c24; padding: 1rem; border-radius: 4px; margin-bottom: 1.5rem; }
        .recipe-form { background: white; padding: 2rem; border-radius: 8px; margin-bottom: 2rem; box-shadow: 0 2px 8px rgba(0,0,0,0.1); }
        .input, .textarea { width: 100%; padding: 0.75rem; margin-bottom: 1rem; border: 1px solid #ddd; border-radius: 4px; font-size: 1rem; font-family: inherit; }
        .textarea { min-height: 150px; resize: vertical; }
        .input:focus, .textarea:focus { outline: none; border-color: #667eea; box-shadow: 0 0 0 3px rgba(102, 126, 234, 0.1); }
        .button-group { display: flex; gap: 1rem; }
        .btn { padding: 0.75rem 1.5rem; border: none; border-radius: 4px; cursor: pointer; font-size: 1rem; transition: background 0.2s; }
        .btn-primary { background: #27ae60; color: white; }
        .btn-primary:hover { background: #229954; }
        .btn-secondary { background: #95a5a6; color: white; }
        .btn-secondary:hover { background: #7f8c8d; }
        .btn-danger { background: #e74c3c; color: white; }
        .btn-danger:hover { background: #c0392b; }
        .recipe-view { background: white; padding: 2rem; border-radius: 8px; box-shadow: 0 2px 8px rgba(0,0,0,0.1); }
        .recipe-header { display: flex; justify-content: space-between; align-items: start; margin-bottom: 2rem; padding-bottom: 2rem; border-bottom: 2px solid #ecf0f1; }
        .recipe-header h1 { margin: 0; color: #2c3e50; }
        .recipe-actions { display: flex; gap: 1rem; }
        .recipe-content { margin-bottom: 2rem; }
        .recipe-content section { margin-bottom: 2rem; }
        .recipe-content h2 { color: #667eea; margin-bottom: 1rem; }
        .recipe-content pre { background: #f8f9fa; padding: 1rem; border-radius: 4px; overflow-x: auto; white-space: pre-wrap; }
        """}</style>
    </div>
}
