import from "@jac/runtime" { Link }
import from store { Recipe, ensure_profile, add_recipe, list_recipes }

def:pub Home -> JsxPage {
    has recipes: list[Recipe] = [],
        title: str = "",
        ingredients: str = "",
        instructions: str = "",
        error: str = "";

    async can with entry {
        await ensure_profile("");
        await load();
    }

    async def load {
        recipes = await list_recipes();
    }

    async def addRecipe(e: FormEvent) {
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
        made: Recipe | None = None;
        made = await add_recipe(title, ing_list, instructions);
        if made is None {
            error = "Failed to add recipe";
            return;
        }
        error = "";
        title = "";
        ingredients = "";
        instructions = "";
        await load();
    }

    <div className="container">
        <h1>My Recipes</h1>

        <div className="card">
            <h2>Add New Recipe</h2>
            <form onSubmit={addRecipe}>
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
                {error and <p className="error-message">{error}</p>}
                <button type="submit" className="btn btn-success">Add Recipe</button>
            </form>
        </div>

        <div className="recipe-grid">
            {[
                <div key={jid(r)} className="recipe-card">
                    <Link to={"/recipes/" + jid(r)} className="recipe-link">
                        <h3>{r.title}</h3>
                        <p><strong>Ingredients:</strong> {len(r.ingredients)} items</p>
                        <p><strong>Instructions:</strong> {len(r.instructions)} characters</p>
                    </Link>
                </div>
                for r in recipes
            ]}
        </div>

        {len(recipes) == 0 and <p className="empty-message">No recipes yet. Add one above!</p>}
    </div>
}
