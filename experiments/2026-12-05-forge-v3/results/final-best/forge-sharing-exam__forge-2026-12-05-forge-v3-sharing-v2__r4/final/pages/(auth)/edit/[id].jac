import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { get_recipe, update_recipe, Recipe }

def:pub EditRecipePage -> JsxPage {
    has recipe: Recipe | None = None,
        recTitle: str = "",
        recIng: str = "",
        recInst: str = "",
        err: str = "";

    params = useParams();
    recipe_id: str = params["id"];
    nav = useNavigate();

    can with [recipe_id] entry { load(); }

    async def load {
        recipe = await get_recipe(recipe_id);
        if recipe is not None {
            recTitle = recipe.title;
            recIng = recipe.ingredients;
            recInst = recipe.instructions;
        }
    }

    async def save {
        updated: bool = False;
        updated = await update_recipe(recipe_id, recTitle, recIng, recInst);
        if updated {
            err = "";
            nav(f"/recipe/{recipe_id}");
        } else {
            err = "Failed to update recipe";
        }
    }

    <div style={{"maxWidth": "600px", "margin": "20px auto", "fontFamily": "sans-serif", "padding": "0 20px"}}>
        <Link to={f"/recipe/{recipe_id}"} style={{"color": "#0066cc", "textDecoration": "none"}}>← Cancel</Link>

        {recipe is not None and <form style={{"display": "flex", "flexDirection": "column", "gap": "15px", "marginTop": "20px"}}>
            <div>
                <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>Title</label>
                <input type="text" value={recTitle}
                    onChange={lambda (e: ChangeEvent) { recTitle = e.target.value; }}
                    style={{"width": "100%", "padding": "8px", "boxSizing": "border-box"}}/>
            </div>
            <div>
                <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>Ingredients</label>
                <textarea value={recIng}
                    onChange={lambda (e: ChangeEvent) { recIng = e.target.value; }}
                    style={{"width": "100%", "minHeight": "120px", "padding": "8px", "fontFamily": "sans-serif", "boxSizing": "border-box"}}/>
            </div>
            <div>
                <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>Instructions</label>
                <textarea value={recInst}
                    onChange={lambda (e: ChangeEvent) { recInst = e.target.value; }}
                    style={{"width": "100%", "minHeight": "120px", "padding": "8px", "fontFamily": "sans-serif", "boxSizing": "border-box"}}/>
            </div>
            {err and <p style={{"color": "red"}}>{err}</p>}
            <button type="button" onClick={lambda { save(); }} style={{"padding": "10px", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Save Changes</button>
        </form>}

        {recipe is None and <p>Recipe not found</p>}
    </div>
}
