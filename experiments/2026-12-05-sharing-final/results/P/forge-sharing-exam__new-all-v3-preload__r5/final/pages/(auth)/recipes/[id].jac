import from "@jac/runtime" { Link, useParams, useNavigate }
import from store {
    get_recipe, can_view_recipe, delete_recipe,
    share_recipe, unshare_recipe, get_recipe_shareable_with
}

def:pub RecipePage -> JsxPage {
    has recipe: dict[str, any] | None = None,
        shareableUsers: list[str] = [],
        sharedWith: list[str] = [],
        shareUsername: str = "",
        error: str = "",
        loading: bool = True;

    params = useParams();
    recipeId: str = params["id"];
    nav = useNavigate();

    can with [recipeId] entry { load(); }

    async def load {
        r = await get_recipe(recipeId);
        if r is None {
            error = "Recipe not found";
            loading = False;
            return;
        }

        canView = await can_view_recipe(recipeId, "user");
        if not canView {
            error = "You don't have access to this recipe";
            loading = False;
            return;
        }

        recipe = {
            "id": recipeId,
            "title": r.title,
            "ingredients": r.ingredients,
            "instructions": r.instructions,
            "owner": r.owner,
            "isOwner": r.owner == "user"
        };

        if recipe["isOwner"] {
            shareableUsers = await get_recipe_shareable_with(recipeId, recipe["owner"]);
        }

        loading = False;
    }

    async def doShare {
        if not shareUsername.strip() {
            error = "Enter a username";
            return;
        }

        ok = await share_recipe(recipeId, "user", shareUsername);
        if not ok {
            error = "Failed to share - user may not exist";
            return;
        }

        shareUsername = "";
        await load();
    }

    async def doUnshare(username: str) {
        ok = await unshare_recipe(recipeId, "user", username);
        if ok {
            await load();
        }
    }

    async def doDelete {
        if confirm("Delete this recipe?") {
            ok = await delete_recipe(recipeId, "user");
            if ok {
                nav("/");
            }
        }
    }

    <div style={{"maxWidth": "800px", "margin": "0 auto"}}>
        <Link to="/" style={{"textDecoration": "none", "color": "#0066cc"}}>← Back to recipes</Link>

        {loading and <p>Loading...</p>}

        {not loading and error and <p style={{"color": "#ff6b6b", "padding": "15px", "background": "#ffe0e0", "borderRadius": "4px"}}>{error}</p>}

        {not loading and recipe is not None and <div>
            <h1 style={{"marginTop": "30px"}}>{recipe["title"]}</h1>
            <p style={{"color": "#666"}}>By {recipe["owner"]}</p>

            <div style={{"marginTop": "30px"}}>
                <h2>Ingredients</h2>
                <div style={{"whiteSpace": "pre-wrap", "fontFamily": "monospace", "backgroundColor": "#f5f5f5", "padding": "15px", "borderRadius": "4px", "lineHeight": "1.6"}}>
                    {recipe["ingredients"]}
                </div>
            </div>

            <div style={{"marginTop": "30px"}}>
                <h2>Instructions</h2>
                <div style={{"whiteSpace": "pre-wrap", "fontFamily": "monospace", "backgroundColor": "#f5f5f5", "padding": "15px", "borderRadius": "4px", "lineHeight": "1.6"}}>
                    {recipe["instructions"]}
                </div>
            </div>

            {recipe["isOwner"] and <div style={{"marginTop": "30px", "padding": "20px", "backgroundColor": "#f0f0f0", "borderRadius": "8px"}}>
                <h2>Share Recipe</h2>

                <div style={{"marginBottom": "20px"}}>
                    <p style={{"color": "#666"}}>Share this recipe with another user by entering their username:</p>
                    <div style={{"display": "flex", "gap": "10px"}}>
                        <input
                            placeholder="Username to share with"
                            value={shareUsername}
                            onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}
                            style={{"flex": 1, "padding": "10px", "border": "1px solid #ccc", "borderRadius": "4px"}}
                        />
                        <button
                            onClick={lambda { doShare(); }}
                            style={{"padding": "10px 20px", "background": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}
                        >
                            Share
                        </button>
                    </div>
                </div>

                {len(shareableUsers) > 0 and <p style={{"fontSize": "12px", "color": "#999"}}>Available to share: {" ".join(shareableUsers)}</p>}
            </div>}

            {recipe["isOwner"] and <div style={{"marginTop": "30px", "display": "flex", "gap": "10px"}}>
                <button
                    onClick={lambda { doDelete(); }}
                    style={{"padding": "10px 20px", "background": "#ff6b6b", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}
                >
                    Delete Recipe
                </button>
                <Link to="/" style={{"padding": "10px 20px", "background": "#ddd", "color": "#333", "textDecoration": "none", "borderRadius": "4px", "display": "flex", "alignItems": "center"}}>
                    Done
                </Link>
            </div>}
        </div>}
    </div>
}
