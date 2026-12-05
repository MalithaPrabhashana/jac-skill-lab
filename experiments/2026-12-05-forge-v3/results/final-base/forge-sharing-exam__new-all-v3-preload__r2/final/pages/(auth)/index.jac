import from "@jac/runtime" { Link, useNavigate }
import from store { Recipe, get_recipes, add_recipe }

def:pub RecipeList -> JsxPage {
    has recipes: list[Recipe] = [],
        showForm: bool = False,
        title: str = "",
        ingredients: str = "",
        instructions: str = "",
        error: str = "";

    nav = useNavigate();

    async def load {
        recipes = await get_recipes();
    }

    async def addRecipe {
        if not title.strip() or not ingredients.strip() or not instructions.strip() {
            error = "All fields required";
            return;
        }
        created: Recipe | None = None;
        created = await add_recipe(title, ingredients, instructions);
        if created is None {
            error = "Failed to create recipe";
            return;
        }
        title = "";
        ingredients = "";
        instructions = "";
        showForm = False;
        error = "";
        await load();
    }

    can with entry {
        stored: str | None = None;
        stored = localStorage.getItem("currentUser");
        if not stored or stored == "" {
            nav("/login");
            return;
        }
        load();
    }

    <div>
        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center", "marginBottom": "2rem"}}>
            <h1 style={{"margin": "0", "color": "#2c3e50"}}>My Recipes</h1>
            <button onClick={lambda { showForm = not showForm; error = ""; }} style={{"padding": "0.75rem 1.5rem", "background": "#27ae60", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "1rem"}}>
                {<>"Cancel"</> if showForm else <>"+ New Recipe"</>}
            </button>
        </div>

        {showForm and <div style={{"background": "white", "padding": "1.5rem", "borderRadius": "8px", "boxShadow": "0 2px 4px rgba(0,0,0,0.1)", "marginBottom": "2rem"}}>
            <h2 style={{"marginTop": "0", "color": "#2c3e50"}}>Create Recipe</h2>
            <div style={{"marginBottom": "1rem"}}>
                <label style={{"display": "block", "marginBottom": "0.5rem", "color": "#333", "fontWeight": "bold"}}>Title</label>
                <input placeholder="Recipe title" value={title}
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                    style={{"width": "100%", "padding": "0.75rem", "border": "1px solid #ddd", "borderRadius": "4px", "fontSize": "1rem", "boxSizing": "border-box"}}/>
            </div>
            <div style={{"marginBottom": "1rem"}}>
                <label style={{"display": "block", "marginBottom": "0.5rem", "color": "#333", "fontWeight": "bold"}}>Ingredients</label>
                <textarea placeholder="One ingredient per line" value={ingredients}
                    onChange={lambda (e: ChangeEvent) { ingredients = e.target.value; }}
                    style={{"width": "100%", "padding": "0.75rem", "border": "1px solid #ddd", "borderRadius": "4px", "fontSize": "1rem", "boxSizing": "border-box", "fontFamily": "inherit", "minHeight": "100px", "resize": "vertical"}}/>
            </div>
            <div style={{"marginBottom": "1rem"}}>
                <label style={{"display": "block", "marginBottom": "0.5rem", "color": "#333", "fontWeight": "bold"}}>Instructions</label>
                <textarea placeholder="Step by step instructions" value={instructions}
                    onChange={lambda (e: ChangeEvent) { instructions = e.target.value; }}
                    style={{"width": "100%", "padding": "0.75rem", "border": "1px solid #ddd", "borderRadius": "4px", "fontSize": "1rem", "boxSizing": "border-box", "fontFamily": "inherit", "minHeight": "120px", "resize": "vertical"}}/>
            </div>
            {error and <p style={{"color": "#e74c3c", "margin": "1rem 0"}}>{error}</p>}
            <button onClick={lambda { addRecipe(); }} style={{"padding": "0.75rem 1.5rem", "background": "#27ae60", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "1rem"}}>
                Save Recipe
            </button>
        </div>}

        <div style={{"display": "grid", "gridTemplateColumns": "repeat(auto-fill, minmax(300px, 1fr))", "gap": "1.5rem"}}>
            {[
                <Link key={jid(r)} to={"/recipe/" + jid(r)} style={{"textDecoration": "none", "color": "inherit"}}>
                    <div style={{"background": "white", "padding": "1.5rem", "borderRadius": "8px", "boxShadow": "0 2px 4px rgba(0,0,0,0.1)", "cursor": "pointer", "transition": "transform 0.2s, box-shadow 0.2s"}} onMouseEnter={lambda (e: MouseEvent) {
                        (e.currentTarget as any).style.transform = "translateY(-4px)";
                        (e.currentTarget as any).style.boxShadow = "0 4px 12px rgba(0,0,0,0.15)";
                    }} onMouseLeave={lambda (e: MouseEvent) {
                        (e.currentTarget as any).style.transform = "translateY(0)";
                        (e.currentTarget as any).style.boxShadow = "0 2px 4px rgba(0,0,0,0.1)";
                    }}>
                        <h3 style={{"margin": "0 0 0.5rem 0", "color": "#2c3e50"}}>{r.title}</h3>
                        <p style={{"margin": "0.5rem 0", "color": "#7f8c8d", "fontSize": "0.9rem"}}>📝 {r.instructions.split("\n")[0]}</p>
                        {r.sharedWith and len(r.sharedWith) > 0 and <p style={{"margin": "0.5rem 0", "color": "#27ae60", "fontSize": "0.85rem"}}>🔗 Shared with {len(r.sharedWith)} {<>"user"</> if len(r.sharedWith) == 1 else <>"users"</>}</p>}
                    </div>
                </Link>
                for r in recipes
            ]}
        </div>

        {len(recipes) == 0 and not showForm and <div style={{"textAlign": "center", "padding": "3rem 1rem", "color": "#7f8c8d"}}>
            <p style={{"fontSize": "1.1rem"}}>No recipes yet. Create one to get started!</p>
        </div>}
    </div>
}
