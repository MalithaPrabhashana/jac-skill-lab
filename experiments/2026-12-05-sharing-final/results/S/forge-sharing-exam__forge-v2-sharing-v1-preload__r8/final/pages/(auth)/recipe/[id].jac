import from "@jac/runtime" { Link, useParams, useNavigate }
import from store {
    Recipe, get_recipe, delete_recipe,
    share_recipe, unshare_recipe
}

def:pub RecipePage -> JsxPage {
    has recipe: Recipe | None = None,
        shareUsername: str = "",
        shareError: str = "",
        shareSuccess: str = "",
        isSharing: bool = False;

    params = useParams();
    recipeId: str = params["id"];
    nav = useNavigate();

    can with [recipeId] entry { load(); }

    async def load {
        recipe = await get_recipe(recipeId);
    }

    async def deleteRecipe {
        if recipe is not None {
            await delete_recipe(jid(recipe));
            nav("/");
        }
    }

    async def shareWithUser {
        if recipe is not None and shareUsername.strip() {
            shareError = "";
            shareSuccess = "";
            ok: bool = False;
            ok = await share_recipe(recipeId, shareUsername);
            if ok {
                shareSuccess = "Recipe shared with " + shareUsername;
                shareUsername = "";
            } else {
                shareError = "Failed to share. User not found or already shared.";
            }
        }
    }

    async def unshareWithUser {
        if recipe is not None and shareUsername.strip() {
            shareError = "";
            shareSuccess = "";
            ok: bool = False;
            ok = await unshare_recipe(recipeId, shareUsername);
            if ok {
                shareSuccess = "Sharing stopped with " + shareUsername;
                shareUsername = "";
            } else {
                shareError = "Failed to stop sharing.";
            }
        }
    }

    <>
        {<div>
            <Link to="/">Back to recipes</Link>
            <p>Recipe not found</p>
        </div> if recipe is None else <div style={{"maxWidth": "600px", "margin": "0 auto"}}>
            <Link to="/" style={{"color": "#0066cc", "textDecoration": "none"}}>← Back to recipes</Link>

            <h1>{recipe.title}</h1>

            <div style={{"marginBottom": "30px"}}>
                <h2>Ingredients</h2>
                <ul>
                    {[
                        <li key={ing}>{ing}</li>
                        for ing in [i for i in recipe.ingredients.split("\n") if i.strip()]
                    ]}
                </ul>
            </div>

            <div style={{"marginBottom": "30px"}}>
                <h2>Instructions</h2>
                <ol>
                    {[
                        <li key={instr}>{instr}</li>
                        for instr in [i for i in recipe.instructions.split("\n") if i.strip()]
                    ]}
                </ol>
            </div>

            <div style={{"marginBottom": "30px", "padding": "15px", "backgroundColor": "#f5f5f5", "borderRadius": "5px"}}>
                <h2>Share Recipe</h2>
                <div style={{"display": "flex", "gap": "10px", "marginBottom": "15px"}}>
                    <input placeholder="Username to share with" value={shareUsername}
                        onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}
                        style={{"flex": "1", "padding": "8px", "fontSize": "14px"}}/>
                    <button onClick={lambda { shareWithUser(); }} style={{"padding": "8px 15px", "cursor": "pointer"}}>Share</button>
                    <button onClick={lambda { unshareWithUser(); }} style={{"padding": "8px 15px", "cursor": "pointer"}}>Stop Sharing</button>
                </div>
                {shareError and <p style={{"color": "red"}}>{shareError}</p>}
                {shareSuccess and <p style={{"color": "green"}}>{shareSuccess}</p>}
            </div>

            <button onClick={lambda { deleteRecipe(); }} style={{"padding": "10px 20px", "backgroundColor": "#ff6b6b", "color": "white", "cursor": "pointer", "border": "none", "borderRadius": "5px"}}>Delete Recipe</button>
        </div>}
    </>
}
