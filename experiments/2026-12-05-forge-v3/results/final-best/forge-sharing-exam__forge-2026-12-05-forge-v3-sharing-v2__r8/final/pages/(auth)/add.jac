import from "@jac/runtime" { useNavigate }
import from store { add_recipe }

def:pub AddRecipe -> JsxPage {
    has title: str = "",
        ingredients: str = "",
        instructions: str = "",
        error: str = "";

    nav = useNavigate();

    async def save(e: FormEvent) {
        e.preventDefault();
        if not title.strip() or not ingredients.strip() or not instructions.strip() {
            error = "All fields are required";
            return;
        }
        made = await add_recipe(title, ingredients, instructions);
        if made is None {
            error = "Failed to add recipe";
            return;
        }
        nav("/");
    }

    <div>
        <h1>Add Recipe</h1>
        <form onSubmit={lambda (e: FormEvent) { save(e); }}>
            <input placeholder="Recipe Title" value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}/>
            <textarea placeholder="Ingredients" value={ingredients}
                onChange={lambda (e: ChangeEvent) { ingredients = e.target.value; }}></textarea>
            <textarea placeholder="Instructions" value={instructions}
                onChange={lambda (e: ChangeEvent) { instructions = e.target.value; }}></textarea>
            <button type="submit">Save Recipe</button>
            <button type="button" onClick={lambda { nav("/"); }}>Cancel</button>
        </form>
        {error and <p>{error}</p>}
    </div>
}
