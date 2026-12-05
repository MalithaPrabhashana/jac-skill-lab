import from "@jac/runtime" { Link, useNavigate }
import from store { Recipe, list_recipes, add_recipe, remove_recipe }

def:pub Home -> JsxPage {
    has recipes: list[Recipe] = [],
        showForm: bool = False,
        newTitle: str = "",
        newIngredients: str = "",
        newInstructions: str = "",
        error: str = "";

    styles = {
        "container": {"padding": "2rem", "maxWidth": "1200px", "margin": "0 auto"},
        "header": {"display": "flex", "justifyContent": "space-between", "alignItems": "center", "marginBottom": "2rem"},
        "addBtn": {"padding": "0.75rem 1.5rem", "backgroundColor": "#00b894", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "1rem", "fontWeight": "bold"},
        "form": {"backgroundColor": "white", "padding": "2rem", "borderRadius": "8px", "marginBottom": "2rem", "boxShadow": "0 2px 4px rgba(0, 0, 0, 0.1)"},
        "input": {"width": "100%", "padding": "0.75rem", "marginBottom": "1rem", "border": "1px solid #dfe6e9", "borderRadius": "4px", "fontSize": "1rem", "boxSizing": "border-box"},
        "textarea": {"width": "100%", "padding": "0.75rem", "marginBottom": "1rem", "border": "1px solid #dfe6e9", "borderRadius": "4px", "fontSize": "1rem", "minHeight": "100px", "fontFamily": "system-ui, sans-serif", "boxSizing": "border-box", "resize": "vertical"},
        "submitBtn": {"width": "100%", "padding": "0.75rem", "backgroundColor": "#0984e3", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "1rem", "fontWeight": "bold"},
        "error": {"color": "#d63031", "marginBottom": "1rem"},
        "recipeGrid": {"display": "grid", "gridTemplateColumns": "repeat(auto-fill, minmax(280px, 1fr))", "gap": "1.5rem"},
        "empty": {"gridColumn": "1 / -1", "textAlign": "center", "color": "#636e72", "fontSize": "1.1rem", "padding": "2rem"},
        "recipeCard": {"backgroundColor": "white", "borderRadius": "8px", "overflow": "hidden", "boxShadow": "0 2px 4px rgba(0, 0, 0, 0.1)", "transition": "transform 0.2s"},
        "cardLink": {"display": "block", "padding": "1.5rem", "textDecoration": "none", "color": "inherit"},
        "cardTitle": {"margin": "0 0 1rem 0", "fontSize": "1.25rem", "color": "#2d3436"},
        "cardButtons": {"display": "flex", "gap": "0.5rem", "padding": "0 1.5rem 1.5rem 1.5rem", "borderTop": "1px solid #f0f0f0"},
        "viewBtn": {"flex": 1, "padding": "0.5rem", "backgroundColor": "#0984e3", "color": "white", "textAlign": "center", "borderRadius": "4px", "textDecoration": "none", "cursor": "pointer"},
        "deleteBtn": {"flex": 1, "padding": "0.5rem", "backgroundColor": "#d63031", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"},
    };

    can with entry { load(); }

    async def load {
        recipes = await list_recipes();
    }

    async def handleAdd(e: FormEvent) {
        e.preventDefault();
        if not newTitle.strip() {
            error = "Title is required";
            return;
        }
        made: Recipe | None = None;
        made = await add_recipe(newTitle, newIngredients, newInstructions);
        if made is None {
            error = "Failed to add recipe";
            return;
        }
        error = "";
        newTitle = "";
        newIngredients = "";
        newInstructions = "";
        showForm = False;
        await load();
    }

    async def handleDelete(id: str) {
        if confirm("Delete this recipe?") {
            ok: bool = False;
            ok = await remove_recipe(id);
            if ok { await load(); }
        }
    }

    <div style={styles["container"]}>
        <div style={styles["header"]}>
            <h1>My Recipes</h1>
            <button onClick={lambda { showForm = not showForm; error = ""; }} style={styles["addBtn"]}>
                {showForm and "Cancel"}{not showForm and "+ Add Recipe"}
            </button>
        </div>

        {showForm and <form onSubmit={handleAdd} style={styles["form"]}>
            <input placeholder="Recipe Title" value={newTitle}
                onChange={lambda (e: ChangeEvent) { newTitle = e.target.value; }}
                style={styles["input"]} required/>
            <textarea placeholder="Ingredients (one per line)" value={newIngredients}
                onChange={lambda (e: ChangeEvent) { newIngredients = e.target.value; }}
                style={styles["textarea"]}></textarea>
            <textarea placeholder="Instructions" value={newInstructions}
                onChange={lambda (e: ChangeEvent) { newInstructions = e.target.value; }}
                style={styles["textarea"]}></textarea>
            {error and <p style={styles["error"]}>{error}</p>}
            <button type="submit" style={styles["submitBtn"]}>Save Recipe</button>
        </form>}

        <div style={styles["recipeGrid"]}>
            {len(recipes) == 0 and <p style={styles["empty"]}>No recipes yet. Add one to get started!</p>}
            {len(recipes) > 0 and [
                <div key={jid(r)} style={styles["recipeCard"]}>
                    <Link to={"/recipe/" + jid(r)} style={styles["cardLink"]}>
                        <h3 style={styles["cardTitle"]}>{r.title}</h3>
                    </Link>
                    <div style={styles["cardButtons"]}>
                        <Link to={"/recipe/" + jid(r)} style={styles["viewBtn"]}>View</Link>
                        <button onClick={lambda { handleDelete(jid(r)); }} style={styles["deleteBtn"]}>Delete</button>
                    </div>
                </div>
                for r in recipes
            ]}
        </div>
    </div>
}
