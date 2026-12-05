import from "@jac/runtime" { Link }
import from store { Recipe, add_recipe, list_recipes, remove_recipe, get_shared_with_me }

def:pub HomePage -> JsxPage {
    has recipes: list[Recipe] = [],
        shared_recipes: list[dict[str, str]] = [],
        title: str = "",
        ingredients: str = "",
        instructions: str = "",
        error: str = "",
        username: str = "",
        loading: bool = True;

    can with entry {
        username = "";
        load();
    }

    async def load {
        loading = True;

        recipes = await list_recipes();
        shared_recipes = await get_shared_with_me(username);

        loading = False;
    }

    async def addRecipe(e: FormEvent) {
        e.preventDefault();

        if not title.strip() or not ingredients.strip() or not instructions.strip() {
            error = "All fields are required";
            return;
        }

        recipe: Recipe | None = None;
        recipe = await add_recipe(title, ingredients, instructions);

        if recipe is None {
            error = "Failed to add recipe";
            return;
        }

        error = "";
        title = "";
        ingredients = "";
        instructions = "";
        await load();
    }

    async def deleteRecipe(recipe_id: str) {
        if confirm("Delete this recipe?") {
            ok: bool = False;
            ok = await remove_recipe(recipe_id);
            if ok {
                await load();
            }
        }
    }

    <div style={{"maxWidth": "1200px", "margin": "0 auto", "padding": "2rem"}}>
        <h1>My Recipes</h1>

        <div style={{"backgroundColor": "white", "padding": "2rem", "borderRadius": "8px", "marginBottom": "2rem", "boxShadow": "0 2px 4px rgba(0,0,0,0.1)"}}>
            <h2>Add New Recipe</h2>
            <form onSubmit={addRecipe}>
                <div style={{"marginBottom": "1rem"}}>
                    <label style={{"display": "block", "marginBottom": "0.5rem", "fontWeight": "bold"}}>Title</label>
                    <input placeholder="Recipe title" value={title}
                        onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                        style={{"width": "100%", "padding": "0.5rem", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box"}}/>
                </div>

                <div style={{"marginBottom": "1rem"}}>
                    <label style={{"display": "block", "marginBottom": "0.5rem", "fontWeight": "bold"}}>Ingredients</label>
                    <textarea placeholder="One ingredient per line" value={ingredients}
                        onChange={lambda (e: ChangeEvent) { ingredients = e.target.value; }}
                        style={{"width": "100%", "padding": "0.5rem", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box", "minHeight": "120px", "fontFamily": "monospace"}}/>
                </div>

                <div style={{"marginBottom": "1rem"}}>
                    <label style={{"display": "block", "marginBottom": "0.5rem", "fontWeight": "bold"}}>Instructions</label>
                    <textarea placeholder="Cooking instructions" value={instructions}
                        onChange={lambda (e: ChangeEvent) { instructions = e.target.value; }}
                        style={{"width": "100%", "padding": "0.5rem", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box", "minHeight": "120px", "fontFamily": "monospace"}}/>
                </div>

                <button type="submit" style={{"backgroundColor": "#4CAF50", "color": "white", "padding": "0.75rem 1.5rem", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}>Add Recipe</button>
            </form>

            {error and <p style={{"color": "#ff6b6b", "marginTop": "1rem"}}>{error}</p>}
        </div>

        {loading and <p>Loading...</p>}

        {not loading and len(recipes) > 0 and <div style={{"marginBottom": "2rem"}}>
            <h2>Your Recipes</h2>
            <div style={{"display": "grid", "gridTemplateColumns": "repeat(auto-fill, minmax(300px, 1fr))", "gap": "1rem"}}>
                {[
                    <div key={jid(r)} style={{"backgroundColor": "white", "padding": "1.5rem", "borderRadius": "8px", "boxShadow": "0 2px 4px rgba(0,0,0,0.1)"}}>
                        <h3 style={{"marginTop": "0", "marginBottom": "0.5rem"}}>{r.title}</h3>
                        <p style={{"color": "#666", "marginBottom": "1rem"}}>
                            {r.ingredients[:60]}...
                        </p>
                        <div style={{"display": "flex", "gap": "0.5rem"}}>
                            <Link to={"/recipe/" + jid(r)} style={{"flex": "1", "padding": "0.5rem", "backgroundColor": "#2196F3", "color": "white", "textDecoration": "none", "borderRadius": "4px", "textAlign": "center"}}>View</Link>
                            <button onClick={lambda { deleteRecipe(jid(r)); }} style={{"flex": "1", "padding": "0.5rem", "backgroundColor": "#ff6b6b", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Delete</button>
                        </div>
                    </div>
                    for r in recipes
                ]}
            </div>
        </div>}

        {not loading and len(recipes) == 0 and <p style={{"backgroundColor": "white", "padding": "2rem", "borderRadius": "8px", "textAlign": "center", "color": "#666"}}>No recipes yet. Create one above!</p>}

        {not loading and len(shared_recipes) > 0 and <div>
            <h2>Shared With Me</h2>
            <div style={{"display": "grid", "gridTemplateColumns": "repeat(auto-fill, minmax(300px, 1fr))", "gap": "1rem"}}>
                {[
                    <div key={sr["recipe_id"]} style={{"backgroundColor": "#f0f8ff", "padding": "1.5rem", "borderRadius": "8px", "boxShadow": "0 2px 4px rgba(0,0,0,0.1)"}}>
                        <h3 style={{"marginTop": "0", "marginBottom": "0.5rem"}}>{sr["title"]}</h3>
                        <p style={{"color": "#666", "marginBottom": "0.5rem"}}>
                            Shared by: <strong>{sr["owner"]}</strong>
                        </p>
                        <p style={{"color": "#666", "marginBottom": "1rem"}}>
                            {sr["ingredients"][:60]}...
                        </p>
                        <Link to={"/shared-recipe/" + sr["owner"] + "/" + sr["recipe_id"]} style={{"display": "block", "padding": "0.5rem", "backgroundColor": "#2196F3", "color": "white", "textDecoration": "none", "borderRadius": "4px", "textAlign": "center"}}>View</Link>
                    </div>
                    for sr in shared_recipes
                ]}
            </div>
        </div>}
    </div>
}
