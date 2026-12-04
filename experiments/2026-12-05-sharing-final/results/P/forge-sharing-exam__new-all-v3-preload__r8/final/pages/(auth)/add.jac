import from "@jac/runtime" { useNavigate }
import from store { Recipe, add_recipe }

def:pub AddRecipePage -> JsxPage {
    has title: str = "";
    has ingredients: str = "";
    has instructions: str = "";
    has username: str = "demo_user";
    has error: str = "";

    nav = useNavigate();

    async def submit(e: FormEvent) {
        e.preventDefault();
        if not title.strip() { error = "Title is required"; return; }
        if not ingredients.strip() { error = "Ingredients are required"; return; }
        if not instructions.strip() { error = "Instructions are required"; return; }

        made: Recipe | None = None;
        made = await add_recipe(title, ingredients, instructions, username);
        if made is None {
            error = "Failed to create recipe";
            return;
        }
        nav("/");
    }

    <div>
        <h1>Create New Recipe</h1>
        {error and <p>{error}</p>}
        <form onSubmit={submit}>
            <div>
                <label>Title</label>
                <input type="text" placeholder="Recipe title" value={title}
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; error = ""; }}/>
            </div>
            <div>
                <label>Ingredients</label>
                <textarea placeholder="List ingredients, one per line" value={ingredients}
                    onChange={lambda (e: ChangeEvent) { ingredients = e.target.value; error = ""; }}></textarea>
            </div>
            <div>
                <label>Instructions</label>
                <textarea placeholder="Step-by-step instructions" value={instructions}
                    onChange={lambda (e: ChangeEvent) { instructions = e.target.value; error = ""; }}></textarea>
            </div>
            <div>
                <button type="submit">Create Recipe</button>
                <button type="button" onClick={lambda { nav("/"); }}>Cancel</button>
            </div>
        </form>
    </div>
}
