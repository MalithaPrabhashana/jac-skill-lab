import from "@jac/runtime" { Link }
import from store { Recipe, add_recipe, list_recipes }

def:pub HomePage -> JsxPage {
    has recipes: list[Recipe] = [],
        showForm: bool = False,
        title: str = "",
        ingredients: str = "",
        instructions: str = "",
        error: str = "";

    can with entry { load(); }

    async def load {
        recipes = await list_recipes();
    }

    async def addRecipe(e: FormEvent) {
        e.preventDefault();
        if not title.strip() or not ingredients.strip() or not instructions.strip() {
            error = "All fields are required";
            return;
        }
        made: Recipe | None = None;
        made = await add_recipe(title, ingredients, instructions);
        if made is None {
            error = "Failed to add recipe";
            return;
        }
        error = "";
        title = "";
        ingredients = "";
        instructions = "";
        showForm = False;
        await load();
    }

    <div class="page">
        <div class="page-header">
            <h1>My Recipes</h1>
            <button class="btn btn-add" onClick={lambda { showForm = not showForm; error = ""; }}>
                {"Cancel" if showForm else "+ New Recipe"}
            </button>
        </div>

        {showForm and <form class="recipe-form" onSubmit={addRecipe}>
            <input class="input" placeholder="Recipe title" value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}/>
            <textarea class="textarea" placeholder="Ingredients (one per line)" value={ingredients}
                onChange={lambda (e: ChangeEvent) { ingredients = e.target.value; }}/>
            <textarea class="textarea" placeholder="Instructions" value={instructions}
                onChange={lambda (e: ChangeEvent) { instructions = e.target.value; }}/>
            {error and <p class="error">{error}</p>}
            <button class="btn btn-primary" type="submit">Save Recipe</button>
        </form>}

        {len(recipes) == 0 and not showForm and <div class="empty">
            <p>No recipes yet. <button class="link-btn" onClick={lambda { showForm = True; }}>Create one!</button></p>
        </div>}

        <div class="recipes-grid">
            {[
                <Link key={jid(r)} to={"/recipes/" + jid(r)} class="recipe-card">
                    <h3>{r.title}</h3>
                </Link>
                for r in recipes
            ]}
        </div>

        <style>{"""
            .page { padding: 0; }
            .page-header {
                display: flex;
                justify-content: space-between;
                align-items: center;
                margin-bottom: 2rem;
            }
            .page-header h1 {
                color: #2c3e50;
                font-size: 2rem;
            }
            .btn-add {
                background: #667eea;
                color: white;
                padding: 0.75rem 1.5rem;
                border: none;
                border-radius: 4px;
                font-size: 1rem;
                cursor: pointer;
            }
            .btn-add:hover { background: #5568d3; }
            .recipe-form {
                background: white;
                padding: 2rem;
                border-radius: 8px;
                margin-bottom: 2rem;
                box-shadow: 0 2px 8px rgba(0,0,0,0.1);
            }
            .input, .textarea {
                width: 100%;
                padding: 0.75rem;
                margin-bottom: 1rem;
                border: 1px solid #ddd;
                border-radius: 4px;
                font-size: 1rem;
                font-family: inherit;
            }
            .textarea { min-height: 100px; resize: vertical; }
            .input:focus, .textarea:focus {
                outline: none;
                border-color: #667eea;
                box-shadow: 0 0 0 3px rgba(102, 126, 234, 0.1);
            }
            .error { color: #e74c3c; margin-bottom: 1rem; }
            .btn-primary {
                background: #27ae60;
                color: white;
                padding: 0.75rem 2rem;
                border: none;
                border-radius: 4px;
                cursor: pointer;
                font-size: 1rem;
            }
            .btn-primary:hover { background: #229954; }
            .empty {
                text-align: center;
                padding: 3rem;
                color: #7f8c8d;
            }
            .link-btn {
                background: none;
                border: none;
                color: #667eea;
                cursor: pointer;
                text-decoration: underline;
            }
            .recipes-grid {
                display: grid;
                grid-template-columns: repeat(auto-fill, minmax(250px, 1fr));
                gap: 1.5rem;
            }
            .recipe-card {
                background: white;
                padding: 1.5rem;
                border-radius: 8px;
                box-shadow: 0 2px 8px rgba(0,0,0,0.1);
                text-decoration: none;
                color: #2c3e50;
                transition: transform 0.2s, box-shadow 0.2s;
            }
            .recipe-card:hover {
                transform: translateY(-4px);
                box-shadow: 0 4px 12px rgba(0,0,0,0.15);
            }
            .recipe-card h3 {
                margin: 0;
                color: #667eea;
            }
        """}</style>
    </div>
}
