import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Recipe, get_recipe, delete_recipe, share_recipe, unshare_recipe, get_shared_target_username, shared_with_me }

def:pub RecipeDetailPage -> JsxPage {
    has recipe: Recipe | None = None,
        sharedWith: str | None = None,
        isShared: bool = False,
        shareUsername: str = "",
        error: str = "";

    params = useParams();
    recipeId: str = params["id"];
    nav = useNavigate();

    can with [recipeId] entry { load(); }

    async def load {
        recipe = await get_recipe(recipeId);
        sharedWith = await get_shared_target_username(recipeId);
        isShared = sharedWith is not None;
    }

    async def deleteRecipe {
        ok = await delete_recipe(recipeId);
        if ok { nav("/"); }
    }

    async def shareIt {
        if not shareUsername.strip() {
            error = "Username required";
            return;
        }
        ok = await share_recipe(recipeId, shareUsername);
        if not ok {
            error = "Failed to share. User might not exist.";
            return;
        }
        error = "";
        shareUsername = "";
        await load();
    }

    async def unshareIt {
        ok = await unshare_recipe(recipeId);
        if ok {
            await load();
        }
    }

    <div>
    {recipe is not None and <div style={{ maxWidth: "600px", margin: "20px auto" }}>
        <div style={{ marginBottom: "20px" }}>
            <Link to="/" style={{ color: "#007bff", textDecoration: "none" }}>← Back to recipes</Link>
        </div>
        <h1>{recipe.title}</h1>

        <div style={{ marginBottom: "20px" }}>
            <h2>Ingredients</h2>
            <ul>
                {[
                    <li key={ing}>{ing}</li>
                    for ing in recipe.ingredients.split("\n")
                    if ing.strip()
                ]}
            </ul>
        </div>

        <div style={{ marginBottom: "20px" }}>
            <h2>Instructions</h2>
            <p style={{ whiteSpace: "pre-wrap" }}>{recipe.instructions}</p>
        </div>

        <div style={{ marginBottom: "20px", padding: "15px", backgroundColor: "#f5f5f5", borderRadius: "4px" }}>
            <h3>Share Recipe</h3>
            {error and <p style={{ color: "red" }}>{error}</p>}
            {isShared and <p style={{ color: "green" }}>Shared with <strong>{sharedWith}</strong></p>}
            {isShared and <button onClick={lambda { unshareIt(); }}>Stop Sharing</button>}
            {not isShared and <div>
                <input placeholder="Username to share with" value={shareUsername}
                    onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}/>
                <button onClick={lambda { shareIt(); }}>Share</button>
            </div>}
        </div>

        <div style={{ display: "flex", gap: "10px" }}>
            <Link to={"/recipe/" + recipeId + "/edit"} style={{ padding: "10px 20px", backgroundColor: "#007bff", color: "white", textDecoration: "none", borderRadius: "4px" }}>Edit</Link>
            <button onClick={lambda { deleteRecipe(); }} style={{ padding: "10px 20px", backgroundColor: "#dc3545", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}>Delete</button>
        </div>
    </div>}
    {recipe is None and <div style={{ maxWidth: "600px", margin: "20px auto" }}>
        <p>Recipe not found</p>
        <Link to="/" style={{ color: "#007bff" }}>Back to recipes</Link>
    </div>}
    </div>
}
