import from "@jac/runtime" { Link, useNavigate, useLocation }
import from store { Recipe, list_recipes, add_recipe }

def:pub RecipeListPage -> JsxPage {
    has recipes: list[Recipe] = [],
        username: str = "",
        newTitle: str = "",
        newIngredients: str = "",
        newInstructions: str = "",
        error: str = "";

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { load(); }

    async def load {
        u: str = "";
        u = localStorage.getItem("jac_username") or "";
        username = u;
        if not username {
            nav("/login");
            return;
        }
        recipes = await list_recipes(username);
    }

    async def addRecipe(e: FormEvent) {
        e.preventDefault();
        if not newTitle.strip() or not newInstructions.strip() {
            error = "Title and instructions required";
            return;
        }

        ingredients: list[str] = [];
        if newIngredients.strip() {
            ing_text: str = newIngredients;
            ingredients = ing_text.split(",");
            ingredients = [i.strip() for i in ingredients];
        }

        made: Recipe | None = None;
        made = await add_recipe(username, newTitle, ingredients, newInstructions);
        if made is None {
            error = "Failed to add recipe";
            return;
        }

        error = "";
        newTitle = "";
        newIngredients = "";
        newInstructions = "";
        await load();
    }

    <div>
        <h1>My Recipes</h1>

        <div>
            <h2>Add New Recipe</h2>
            <form onSubmit={addRecipe}>
                <input
                    placeholder="Recipe title"
                    value={newTitle}
                    onChange={lambda (e: ChangeEvent) { newTitle = e.target.value; }}/>

                <input
                    placeholder="Ingredients (comma-separated)"
                    value={newIngredients}
                    onChange={lambda (e: ChangeEvent) { newIngredients = e.target.value; }}/>

                <textarea
                    placeholder="Instructions"
                    value={newInstructions}
                    onChange={lambda (e: ChangeEvent) { newInstructions = e.target.value; }}></textarea>

                <button type="submit">Add Recipe</button>
            </form>
            {error and <p>{error}</p>}
        </div>

        <div>
            <h2>Your Recipes</h2>
            {len(recipes) == 0 and <p>No recipes yet. Add one above!</p>}
            <div>
                {[
                    <div key={jid(r)}>
                        <h3>{r.title}</h3>
                        <p>{<span>Your recipe</span> if r.owner == username else <span>{"Shared by " + r.owner}</span>}</p>
                        {len(r.ingredients) > 0 and <p>{"📝 " + str(len(r.ingredients)) + " ingredients"}</p>}
                        <Link to={"/recipes/" + jid(r)}>View &amp; Edit</Link>
                    </div>
                    for r in recipes
                ]}
            </div>
        </div>
    </div>
}
