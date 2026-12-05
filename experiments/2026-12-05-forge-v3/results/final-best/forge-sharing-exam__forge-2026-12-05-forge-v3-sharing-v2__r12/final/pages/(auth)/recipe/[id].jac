import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Recipe, get_recipe, remove_recipe, share_recipe, unshare_recipe, get_shared_users }

def:pub RecipePage -> JsxPage {
    has recipe: Recipe | None = None,
        sharedUsers: list[str] = [],
        shareUsername: str = "",
        shareError: str = "",
        shareSuccess: str = "",
        isOwner: bool = True;

    params = useParams();
    recipeId: str = params["id"];
    nav = useNavigate();

    can with [recipeId] entry { load(); }

    async def load {
        recipe = await get_recipe(recipeId);
        if recipe is not None {
            sharedUsers = await get_shared_users(recipeId);
        }
    }

    async def doShare {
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
        shareError = "";
        shareSuccess = "Shared!";
        shareUsername = "";
        await load();
    }

    async def doUnshare(user: str) {
        ok: bool = False;
        ok = await unshare_recipe(recipeId, user);
        if ok {
            await load();
        }
    }

    async def deleteRecipe {
        ok: bool = False;
        ok = await remove_recipe(recipeId);
        if ok {
            nav("/");
        }
    }

    <div>
        <Link to="/" style={{ color: "#2196F3", textDecoration: "none" }}>← Back</Link>
        {recipe is None and <p>Recipe not found or you don't have access to it.</p>}
        {recipe is not None and <>
            <h1>{recipe.title}</h1>

            <div style={{ marginBottom: "30px" }}>
                <h2>Ingredients</h2>
                <div style={{ whiteSpace: "pre-wrap", fontFamily: "monospace", backgroundColor: "#f5f5f5", padding: "12px", borderRadius: "4px" }}>{recipe.ingredients}</div>
            </div>

            <div style={{ marginBottom: "30px" }}>
                <h2>Instructions</h2>
                <div style={{ whiteSpace: "pre-wrap", fontFamily: "monospace", backgroundColor: "#f5f5f5", padding: "12px", borderRadius: "4px" }}>{recipe.instructions}</div>
            </div>

            <div style={{ border: "1px solid #ddd", padding: "15px", borderRadius: "8px", marginBottom: "20px" }}>
                <h2>Share Recipe</h2>
                <div style={{ marginBottom: "15px" }}>
                    <input placeholder="Username to share with" value={shareUsername}
                        onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; shareError = ""; shareSuccess = ""; }}
                        style={{ width: "100%", padding: "8px", marginBottom: "10px", boxSizing: "border-box" }}/>
                    <button onClick={lambda { doShare(); }} style={{ padding: "8px 16px", backgroundColor: "#2196F3", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}>Share</button>
                </div>
                {shareError and <p style={{ color: "red" }}>{shareError}</p>}
                {shareSuccess and <p style={{ color: "green" }}>{shareSuccess}</p>}

                {len(sharedUsers) > 0 and <>
                    <h3>Currently shared with:</h3>
                    <ul>
                        {[
                            <li key={user} style={{ marginBottom: "8px" }}>
                                <span>{user}</span>
                                <button onClick={lambda { doUnshare(user); }} style={{ marginLeft: "10px", padding: "4px 8px", backgroundColor: "#f44336", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontSize: "0.9em" }}>Unshare</button>
                            </li>
                            for user in sharedUsers
                        ]}
                    </ul>
                </>}
            </div>

            <button onClick={lambda { deleteRecipe(); }} style={{ padding: "8px 16px", backgroundColor: "#f44336", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}>Delete Recipe</button>
        </>}
    </div>
}
