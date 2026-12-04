import from "@jac/runtime" { Link }
import from store { Recipe, list_recipes, add_recipe }

def:pub Home -> JsxPage {
    has recipes: list[Recipe] = [];
    has newTitle: str = "";
    has newIngredients: str = "";
    has newInstructions: str = "";
    has error: str = "";
    has showForm: bool = False;

    can with entry { load(); }

    async def load {
        recipes = await list_recipes();
    }

    async def addRecipe {
        made: Recipe | None = None;
        made = await add_recipe(newTitle, newIngredients, newInstructions);
        if made is None {
            error = "Failed to add recipe (all fields required)";
            return;
        }
        error = "";
        newTitle = "";
        newIngredients = "";
        newInstructions = "";
        showForm = False;
        await load();
    }

    <div>
        <h1>My Recipes</h1>

        <button onClick={lambda { showForm = not showForm; }}>
            {showForm and "Cancel" or "Add Recipe"}
        </button>

        {showForm and <div>
            <h2>Add New Recipe</h2>
            <div>
                <input placeholder="Recipe Title" value={newTitle}
                    onChange={lambda (e: ChangeEvent) { newTitle = e.target.value; }}/>
                <textarea placeholder="Ingredients (one per line)" value={newIngredients}
                    onChange={lambda (e: ChangeEvent) { newIngredients = e.target.value; }}/>
                <textarea placeholder="Instructions" value={newInstructions}
                    onChange={lambda (e: ChangeEvent) { newInstructions = e.target.value; }}/>
                <button onClick={lambda { addRecipe(); }}>Save Recipe</button>
            </div>
            {error and <p>{error}</p>}
        </div>}

        <div>
            <h2>Your Recipes</h2>
            {recipes and len(recipes) > 0 and <ul>
                {[
                    <li key={jid(r)}>
                        <Link to={"/recipes/" + jid(r)}>
                            {r.title}
                        </Link>
                        {len(r.shared_with) > 0 and <p>Shared with {len(r.shared_with)} user(s)</p>}
                    </li>
                    for r in recipes
                ]}
            </ul>}
            {not recipes or len(recipes) == 0 and <p>No recipes yet. Add one to get started!</p>}
        </div>
    </div>
}
