import from "@jac/runtime" { Link, useNavigate }
import from store { Recipe, add_recipe, list_my_recipes, get_shared_recipes, delete_recipe }

def:pub Home -> JsxPage {
    has username: str = "";
    has myRecipes: list[Recipe] = [];
    has sharedRecipes: list[Recipe] = [];
    has title: str = "";
    has ingredients: str = "";
    has instructions: str = "";
    has error: str = "";
    has success: str = "";
    
    nav = useNavigate();

    can with entry {
        load();
    }

    async def load {
        username = localStorage.getItem("username") or "";
        if not username {
            nav("/login");
            return;
        }
        myRecipes = await list_my_recipes(username);
        sharedRecipes = await get_shared_recipes(username);
    }

    async def addRecipe(e: FormEvent) {
        e.preventDefault();
        if not title.strip() or not ingredients.strip() or not instructions.strip() {
            error = "All fields required";
            return;
        }
        result: Recipe | None = None;
        result = await add_recipe(username, title, ingredients, instructions);
        if result is None {
            error = "Failed to add recipe";
            return;
        }
        error = "";
        success = "Recipe added!";
        title = "";
        ingredients = "";
        instructions = "";
        await load();
        setTimeout(lambda { success = ""; }, 3000);
    }

    async def remove(recipe_id: str) {
        if confirm("Delete this recipe?") {
            ok: bool = False;
            ok = await delete_recipe(recipe_id, username);
            if ok {
                await load();
            }
        }
    }

    <>
        <div>
            <h1>My Recipes</h1>

            <div style={{"backgroundColor": "#f9f9f9", "padding": "2rem", "borderRadius": "8px", "marginBottom": "2rem"}}>
                <h2 style={{"marginTop": "0"}}>Add a Recipe</h2>
                <form onSubmit={addRecipe} style={{"display": "flex", "flexDirection": "column", "gap": "1rem"}}>
                    <input 
                        placeholder="Recipe title" 
                        value={title}
                        onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                        style={{"padding": "0.75rem", "border": "1px solid #ddd", "borderRadius": "4px", "fontSize": "1rem"}}
                    />
                    <textarea 
                        placeholder="Ingredients (one per line)" 
                        value={ingredients}
                        onChange={lambda (e: ChangeEvent) { ingredients = e.target.value; }}
                        style={{"padding": "0.75rem", "border": "1px solid #ddd", "borderRadius": "4px", "fontSize": "1rem", "minHeight": "100px", "fontFamily": "system-ui"}}
                    />
                    <textarea 
                        placeholder="Instructions" 
                        value={instructions}
                        onChange={lambda (e: ChangeEvent) { instructions = e.target.value; }}
                        style={{"padding": "0.75rem", "border": "1px solid #ddd", "borderRadius": "4px", "fontSize": "1rem", "minHeight": "100px", "fontFamily": "system-ui"}}
                    />
                    {error and <p style={{"color": "#ff6b6b", "margin": "0"}}>{error}</p>}
                    {success and <p style={{"color": "#4caf50", "margin": "0"}}>{success}</p>}
                    <button 
                        type="submit"
                        style={{"padding": "0.75rem", "backgroundColor": "#4caf50", "color": "white", "border": "none", "borderRadius": "4px", "fontSize": "1rem", "cursor": "pointer", "fontWeight": "bold"}}
                    >
                        Add Recipe
                    </button>
                </form>
            </div>

            <div style={{"marginBottom": "3rem"}}>
                <h2>Your Recipes</h2>
                {len(myRecipes) == 0 and <p style={{"color": "#666"}}>No recipes yet. Add one above!</p>}
                <div style={{"display": "grid", "gridTemplateColumns": "repeat(auto-fill, minmax(300px, 1fr))", "gap": "1.5rem"}}>
                    {[
                        <div key={jid(recipe)} style={{"border": "1px solid #ddd", "borderRadius": "8px", "padding": "1.5rem", "backgroundColor": "white", "boxShadow": "0 1px 3px rgba(0,0,0,0.1)"}}>
                            <h3 style={{"margin": "0 0 1rem 0"}}>{recipe.title}</h3>
                            <div style={{"display": "flex", "gap": "0.5rem", "marginBottom": "1rem"}}>
                                <Link 
                                    to={"/recipe/" + jid(recipe)}
                                    style={{"flex": "1", "padding": "0.5rem", "backgroundColor": "#333", "color": "white", "textDecoration": "none", "textAlign": "center", "borderRadius": "4px", "cursor": "pointer"}}
                                >
                                    View
                                </Link>
                                <button 
                                    onClick={lambda { remove(jid(recipe)); }}
                                    style={{"flex": "1", "padding": "0.5rem", "backgroundColor": "#ff6b6b", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}
                                >
                                    Delete
                                </button>
                            </div>
                        </div>
                        for recipe in myRecipes
                    ]}
                </div>
            </div>

            {len(sharedRecipes) > 0 and <div>
                <h2>Shared with You</h2>
                <div style={{"display": "grid", "gridTemplateColumns": "repeat(auto-fill, minmax(300px, 1fr))", "gap": "1.5rem"}}>
                    {[
                        <div key={jid(recipe)} style={{"border": "2px solid #ddd", "borderRadius": "8px", "padding": "1.5rem", "backgroundColor": "#fafafa", "boxShadow": "0 1px 3px rgba(0,0,0,0.1)"}}>
                            <p style={{"margin": "0 0 0.5rem 0", "fontSize": "0.9rem", "color": "#666"}}>From {recipe.owner}</p>
                            <h3 style={{"margin": "0 0 1rem 0"}}>{recipe.title}</h3>
                            <Link 
                                to={"/recipe/" + jid(recipe)}
                                style={{"display": "block", "padding": "0.5rem", "backgroundColor": "#333", "color": "white", "textDecoration": "none", "textAlign": "center", "borderRadius": "4px", "cursor": "pointer"}}
                            >
                                View
                            </Link>
                        </div>
                        for recipe in sharedRecipes
                    ]}
                </div>
            </div>}
        </div>
    </>
}
