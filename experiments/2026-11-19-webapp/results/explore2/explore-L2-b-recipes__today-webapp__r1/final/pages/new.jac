"""/new - form to create a recipe; saves and goes to its page."""

import from "@jac/runtime" { useNavigate }
import from store { create_recipe }

def:pub NewRecipe -> JsxPage {
    has title: str = "";
    has ingredients: str = "";
    has steps: str = "";

    nav = useNavigate();

    async def save(e: FormEvent) {
        e.preventDefault();
        ingredientList = [
            part.strip() for part in ingredients.split(",") if part.strip()
        ];
        recipe = await create_recipe(title, ingredientList, steps);
        nav(f"/recipes/{jid(recipe)}");
    }

    return <div>
        <h1>New recipe</h1>
        <form onSubmit={save}>
            <div>
                <input
                    type="text"
                    value={title}
                    placeholder="Title"
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                />
            </div>
            <div>
                <input
                    type="text"
                    value={ingredients}
                    placeholder="Ingredients (comma separated)"
                    onChange={lambda (e: ChangeEvent) { ingredients = e.target.value; }}
                />
            </div>
            <div>
                <textarea
                    value={steps}
                    placeholder="Steps"
                    onChange={lambda (e: ChangeEvent) { steps = e.target.value; }}
                />
            </div>
            <button type="submit">Save</button>
        </form>
    </div>;
}
