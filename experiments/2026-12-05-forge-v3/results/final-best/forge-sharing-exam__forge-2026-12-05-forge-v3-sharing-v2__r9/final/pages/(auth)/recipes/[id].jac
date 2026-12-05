import from "@jac/runtime" { Link, useParams }
import from store { get_recipe, share_recipe, unshare_recipe }

def:pub RecipeDetail -> JsxPage {
    has recipe: dict[str, str] | None = None;
    has shareUsername: str = "";
    has shareError: str = "";
    has shareSuccess: str = "";

    params = useParams();
    recipeId: str = params["id"];

    can with [recipeId] entry { load(); }

    async def load {
        r = await get_recipe(recipeId);
        if r is not None {
            recipe = {
                "id": jid(r),
                "title": r.title,
                "ingredients": r.ingredients,
                "instructions": r.instructions
            };
        }
        shareUsername = "";
        shareError = "";
        shareSuccess = "";
    }

    async def doShare(e: FormEvent) {
        e.preventDefault();
        if not shareUsername.strip() {
            shareError = "Enter a username";
            return;
        }
        ok: bool = False;
        ok = await share_recipe(recipeId, shareUsername);
        if not ok {
            shareError = "Could not share with that user";
            return;
        }
        shareSuccess = "Recipe shared with " + shareUsername + "!";
        shareUsername = "";
    }

    <div style={{"maxWidth": "800px"}}>
        {recipe is None and <p>Recipe not found</p>}

        {recipe is not None and <div>
            <Link to="/" style={{"color": "#007bff", "textDecoration": "none", "marginBottom": "1.5rem", "display": "inline-block"}}>Back to Recipes</Link>

            <h1 style={{"marginBottom": "0.5rem"}}>{recipe["title"]}</h1>

            <div style={{"display": "grid", "gridTemplateColumns": "1fr 1fr", "gap": "2rem", "marginBottom": "2rem"}}>
                <div style={{"backgroundColor": "#f9f9f9", "padding": "1.5rem", "borderRadius": "8px"}}>
                    <h2 style={{"fontSize": "1.1rem", "marginBottom": "1rem"}}>Ingredients</h2>
                    <div style={{"whiteSpace": "preWrap", "lineHeight": "1.6"}}>
                        {recipe["ingredients"]}
                    </div>
                </div>

                <div style={{"backgroundColor": "#f9f9f9", "padding": "1.5rem", "borderRadius": "8px"}}>
                    <h2 style={{"fontSize": "1.1rem", "marginBottom": "1rem"}}>Instructions</h2>
                    <div style={{"whiteSpace": "preWrap", "lineHeight": "1.6"}}>
                        {recipe["instructions"]}
                    </div>
                </div>
            </div>

            <div style={{"backgroundColor": "#f0f0f0", "padding": "1.5rem", "borderRadius": "8px"}}>
                <h2 style={{"fontSize": "1.1rem", "marginBottom": "1rem"}}>Share this recipe</h2>

                <form onSubmit={doShare} style={{"marginBottom": "1rem"}}>
                    <div style={{"display": "flex", "gap": "0.5rem"}}>
                        <input placeholder="Username" value={shareUsername}
                            onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}
                            style={{"flex": "1", "padding": "0.5rem", "border": "1px solid #ddd", "borderRadius": "4px"}}/>
                        <button type="submit" style={{"padding": "0.5rem 1rem", "backgroundColor": "#28a745", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Share</button>
                    </div>
                </form>

                {shareError and <p style={{"color": "#dc3545", "marginBottom": "0.5rem"}}>{shareError}</p>}
                {shareSuccess and <p style={{"color": "#28a745", "marginBottom": "0.5rem"}}>{shareSuccess}</p>}
            </div>
        </div>}
    </div>
}
