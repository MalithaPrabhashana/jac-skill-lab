import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { get_recipe, remove_recipe, get_username, Recipe }

def:pub RecipePage -> JsxPage {
    has recipe: Recipe | None = None,
        recOwner: str = "",
        recTitle: str = "",
        recIng: str = "",
        recInst: str = "";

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
            recOwner = await get_username();
        }
    }

    async def deleteRecipe {
        ok: bool = False;
        ok = await remove_recipe(recipe_id);
        if ok {
            nav("/");
        }
    }

    <div style={{"maxWidth": "700px", "margin": "20px auto", "fontFamily": "sans-serif", "padding": "0 20px"}}>
        <Link to="/" style={{"color": "#0066cc", "textDecoration": "none"}}>← Back to recipes</Link>

        {recipe is not None and <div style={{"marginTop": "20px"}}>
            <h1>{recTitle}</h1>
            <p style={{"color": "#666"}}>by {recOwner}</p>

            <div style={{"marginTop": "20px", "padding": "15px", "backgroundColor": "#f9f9f9", "borderRadius": "8px"}}>
                <h2>Ingredients</h2>
                <div style={{"whiteSpace": "pre-wrap"}}>{recIng}</div>
            </div>

            <div style={{"marginTop": "15px", "padding": "15px", "backgroundColor": "#f9f9f9", "borderRadius": "8px"}}>
                <h2>Instructions</h2>
                <div style={{"whiteSpace": "pre-wrap"}}>{recInst}</div>
            </div>

            <div style={{"marginTop": "20px", "display": "flex", "gap": "10px"}}>
                <Link to={f"/edit/{recipe_id}"} style={{"textDecoration": "none"}}>
                    <button style={{"padding": "10px 20px", "backgroundColor": "#2196F3", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Edit</button>
                </Link>
                <button onClick={lambda { deleteRecipe(); }} style={{"padding": "10px 20px", "backgroundColor": "#f44336", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Delete</button>
                <Link to={f"/share/{recipe_id}"} style={{"marginLeft": "auto", "textDecoration": "none"}}>
                    <button style={{"padding": "10px 20px", "backgroundColor": "#FF9800", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Share</button>
                </Link>
            </div>
        </div>}

        {recipe is None and <p>Recipe not found</p>}
    </div>
}
