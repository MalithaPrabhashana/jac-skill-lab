import from "@jac/runtime" { Link }
import from store { Recipe, list_recipes, add_recipe }

def:pub Home -> JsxPage {
    has recipes: list[Recipe] = [],
        title: str = "",
        ingredients: str = "",
        instructions: str = "",
        error: str = "";

    can with entry { load(); }

    async def load {
        recipes = await list_recipes();
    }

    async def add {
        if not title.strip() or not ingredients.strip() or not instructions.strip() {
            error = "All fields required";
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
        await load();
    }

    <div>
        <h1>My Recipes</h1>

        <div style={{border: "1px solid #ddd", padding: "15px", marginBottom: "20px", borderRadius: "4px"}}>
            <h2>Add New Recipe</h2>
            <input placeholder="Recipe Title" value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                style={{width: "100%", padding: "8px", marginBottom: "10px", boxSizing: "border-box"}}/>
            <textarea placeholder="Ingredients (one per line)" value={ingredients}
                onChange={lambda (e: ChangeEvent) { ingredients = e.target.value; }}
                style={{width: "100%", padding: "8px", marginBottom: "10px", boxSizing: "border-box", minHeight: "100px"}}/>
            <textarea placeholder="Instructions" value={instructions}
                onChange={lambda (e: ChangeEvent) { instructions = e.target.value; }}
                style={{width: "100%", padding: "8px", marginBottom: "10px", boxSizing: "border-box", minHeight: "100px"}}/>
            {error and <p style={{color: "red"}}>{error}</p>}
            <button onClick={lambda { add(); }}
                style={{padding: "8px 15px", background: "#28a745", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", marginRight: "10px"}}>
                Save Recipe
            </button>
        </div>

        {len(recipes) == 0 and <p>No recipes yet. Add one to get started!</p>}
        <div>
            {[
                <div key={jid(r)} style={{border: "1px solid #eee", padding: "15px", marginBottom: "10px", borderRadius: "4px", display: "flex", justifyContent: "space-between", alignItems: "center"}}>
                    <div>
                        <h3 style={{margin: "0 0 5px 0"}}>{r.title}</h3>
                        <p style={{margin: "0", fontSize: "0.9em", color: "#666"}}>{len(r.shared_with)} user(s) shared with</p>
                    </div>
                    <Link to={"/recipe/" + jid(r)}
                        style={{padding: "8px 15px", background: "#007bff", color: "white", textDecoration: "none", borderRadius: "4px", whiteSpace: "nowrap"}}>
                        View & Share
                    </Link>
                </div>
                for r in recipes
            ]}
        </div>
    </div>
}
