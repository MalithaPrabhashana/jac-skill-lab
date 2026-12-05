import from "@jac/runtime" { Link, useNavigate }
import from store { Recipe, list_my_recipes, list_shared_recipes, add_recipe }

def:pub RecipeListPage -> JsxPage {
    has username: str = "";
    has myRecipes: list[Recipe] = [];
    has sharedRecipes: list[Recipe] = [];
    has newTitle: str = "";
    has newIngredients: str = "";
    has newInstructions: str = "";
    has error: str = "";
    has success: str = "";

    nav = useNavigate();

    can with entry {
        # Get username from localStorage
        u: str = localStorage.getItem("username") or "";
        username = u;
        load();
    }

    async def load {
        if not username { nav("/login"); return; }
        myRecipes = await list_my_recipes(username);
        sharedRecipes = await list_shared_recipes(username);
        success = "";
    }

    async def addRecipe {
        if not newTitle.strip() or not newIngredients.strip() or not newInstructions.strip() {
            error = "All fields are required";
            return;
        }
        created: Recipe | None = None;
        created = await add_recipe(username, newTitle, newIngredients, newInstructions);
        if created is None {
            error = "Failed to create recipe";
            return;
        }
        error = "";
        success = "Recipe added!";
        newTitle = "";
        newIngredients = "";
        newInstructions = "";
        await load();
    }

    <div>
        <div style={{"marginBottom": "30px"}}>
            <h2>Add New Recipe</h2>
            <div style={{"backgroundColor": "#f9f9f9", "padding": "20px", "borderRadius": "8px"}}>
                <div style={{"marginBottom": "15px"}}>
                    <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>Title</label>
                    <input
                        placeholder="Recipe title"
                        value={newTitle}
                        onChange={lambda (e: ChangeEvent) { newTitle = e.target.value; }}
                        style={{"width": "100%", "padding": "10px", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box"}}
                    />
                </div>
                <div style={{"marginBottom": "15px"}}>
                    <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>Ingredients</label>
                    <textarea
                        placeholder="One ingredient per line"
                        value={newIngredients}
                        onChange={lambda (e: ChangeEvent) { newIngredients = e.target.value; }}
                        style={{"width": "100%", "padding": "10px", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box", "minHeight": "100px", "fontFamily": "system-ui"}}
                    />
                </div>
                <div style={{"marginBottom": "15px"}}>
                    <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>Instructions</label>
                    <textarea
                        placeholder="Cooking instructions"
                        value={newInstructions}
                        onChange={lambda (e: ChangeEvent) { newInstructions = e.target.value; }}
                        style={{"width": "100%", "padding": "10px", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box", "minHeight": "100px", "fontFamily": "system-ui"}}
                    />
                </div>
                {error and <p style={{"color": "#d32f2f", "marginBottom": "15px"}}>{error}</p>}
                {success and <p style={{"color": "#4CAF50", "marginBottom": "15px"}}>{success}</p>}
                <button
                    onClick={lambda { addRecipe(); }}
                    style={{"padding": "10px 20px", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}
                >Add Recipe</button>
            </div>
        </div>

        <div style={{"marginBottom": "30px"}}>
            <h2>My Recipes ({len(myRecipes)})</h2>
            {myRecipes and len(myRecipes) > 0 and
                <div style={{"display": "grid", "gridTemplateColumns": "repeat(auto-fill, minmax(250px, 1fr))", "gap": "15px"}}>
                    {[
                        <Link key={jid(r)} to={"/recipe/" + jid(r)} style={{"textDecoration": "none"}}>
                            <div style={{"backgroundColor": "#f0f7ff", "padding": "15px", "borderRadius": "8px", "border": "2px solid #2196F3", "cursor": "pointer", "hover": {"backgroundColor": "#e3f2fd"}}}>
                                <h3 style={{"margin": "0 0 10px 0", "color": "#1976D2"}}>{r.title}</h3>
                                <p style={{"margin": "0", "color": "#666", "fontSize": "14px"}}>📝 Shared with {len(r.shared_with)} user(s)</p>
                            </div>
                        </Link>
                        for r in myRecipes
                    ]}
                </div>
            }
            {not myRecipes or len(myRecipes) == 0 and <p style={{"color": "#999"}}>No recipes yet. Create one above!</p>}
        </div>

        <div>
            <h2>Shared With Me ({len(sharedRecipes)})</h2>
            {sharedRecipes and len(sharedRecipes) > 0 and
                <div style={{"display": "grid", "gridTemplateColumns": "repeat(auto-fill, minmax(250px, 1fr))", "gap": "15px"}}>
                    {[
                        <div key={jid(r)} style={{"backgroundColor": "#fff9e6", "padding": "15px", "borderRadius": "8px", "border": "2px solid #FFC107"}}>
                            <h3 style={{"margin": "0 0 5px 0"}}>{r.title}</h3>
                            <p style={{"margin": "0 0 10px 0", "color": "#666", "fontSize": "14px"}}>By {r.owner}</p>
                            <Link to={"/recipe/" + jid(r)} style={{"color": "#2196F3", "textDecoration": "none", "fontWeight": "bold"}}>View Recipe →</Link>
                        </div>
                        for r in sharedRecipes
                    ]}
                </div>
            }
            {not sharedRecipes or len(sharedRecipes) == 0 and <p style={{"color": "#999"}}>No recipes shared with you yet.</p>}
        </div>
    </div>
}
