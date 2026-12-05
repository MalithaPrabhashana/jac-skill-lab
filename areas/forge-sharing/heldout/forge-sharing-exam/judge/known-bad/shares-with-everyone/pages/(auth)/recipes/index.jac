import from "@jac/runtime" { Link }
import from store { RecipeSummary, add_recipe, list_my_recipes }

def:pub RecipesPage -> JsxPage {
    has recipes: list[RecipeSummary] = [],
        title: str = "",
        ingredients: str = "",
        instructions: str = "",
        error: str = "";

    can with entry {
        load();
    }

    async def load {
        recipes = await list_my_recipes();
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        made: RecipeSummary | None = None;
        made = await add_recipe(title, ingredients, instructions);
        if made is None {
            error = "Could not add recipe";
            return;
        }
        error = "";
        title = "";
        ingredients = "";
        instructions = "";
        await load();
    }

    <div>
        <h1>My recipes</h1>
        <form onSubmit={add}>
            <input
                value={title}
                placeholder="Title"
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
            />
            <textarea
                value={ingredients}
                placeholder="Ingredients"
                onChange={lambda (e: ChangeEvent) { ingredients = e.target.value; }}
            />
            <textarea
                value={instructions}
                placeholder="Instructions"
                onChange={lambda (e: ChangeEvent) { instructions = e.target.value; }}
            />
            <button type="submit">Add recipe</button>
        </form>
        {<p>{error}</p> if error else None}
        <ul>
            {[<li key={r.id}><Link to={f"/recipes/{r.id}"}>{r.title}</Link></li> for r in recipes]}
        </ul>
    </div>
}
