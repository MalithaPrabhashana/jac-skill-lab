import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Recipe, get_recipe, get_recipe_owner, is_recipe_owned_by_me, update_recipe, delete_recipe, share_recipe, unshare_recipe, list_shared_with }

def:pub RecipeDetail -> JsxPage {
    has recipe: Recipe | None = None,
        owner: str = "",
        isOwner: bool = False,
        isEditing: bool = False,
        title: str = "",
        ingredients: str = "",
        instructions: str = "",
        shareUsername: str = "",
        sharedWith: list[str] = [],
        error: str = "";

    params = useParams();
    recipeId: str = params["id"];
    nav = useNavigate();

    can with [recipeId] entry { load(); }

    async def load {
        recipe = await get_recipe(recipeId);
        if recipe is not None {
            isOwner = await is_recipe_owned_by_me(recipeId);
            owner = await get_recipe_owner(recipeId);
            title = recipe.title;
            ingredients = ",".join(recipe.ingredients);
            instructions = recipe.instructions;
            if isOwner {
                sharedWith = await list_shared_with(recipeId);
            }
        }
    }

    async def saveRecipe {
        if not title.strip() or not ingredients.strip() or not instructions.strip() {
            error = "All fields are required";
            return;
        }

        ing_list: list[str] = [i.strip() for i in ingredients.split(",")];
        ok: bool = False;
        ok = await update_recipe(recipeId, title, ing_list, instructions);

        if not ok {
            error = "Failed to update recipe";
            return;
        }

        error = "";
        isEditing = False;
        await load();
    }

    async def doDeleteRecipe {
        ok: bool = False;
        ok = await delete_recipe(recipeId);
        if ok {
            nav("/");
        } else {
            error = "Failed to delete recipe";
        }
    }

    async def doShareRecipe {
        if not shareUsername.strip() {
            error = "Enter a username";
            return;
        }

        ok: bool = False;
        ok = await share_recipe(recipeId, shareUsername);

        if not ok {
            error = "Failed to share recipe";
            return;
        }

        error = "";
        shareUsername = "";
        await load();
    }

    async def doUnshareRecipe(username: str) {
        ok: bool = False;
        ok = await unshare_recipe(recipeId, username);
        if ok {
            await load();
        } else {
            error = "Failed to unshare recipe";
        }
    }

    <div>
        <Link to="/" style={{ color: "#0066cc", textDecoration: "none", marginBottom: "20px", display: "block" }}>← Back to Recipes</Link>

        {recipe is not None and
            <div>
                {<div>
                    <h1>Edit Recipe</h1>
                    <div style={{ display: "flex", flexDirection: "column", gap: "10px" }}>
                        <input placeholder="Title" value={title}
                            onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                            style={{ padding: "8px", fontSize: "16px" }}/>
                        <textarea placeholder="Ingredients (comma-separated)" value={ingredients}
                            onChange={lambda (e: ChangeEvent) { ingredients = e.target.value; }}
                            style={{ padding: "8px", minHeight: "80px" }}/>
                        <textarea placeholder="Instructions" value={instructions}
                            onChange={lambda (e: ChangeEvent) { instructions = e.target.value; }}
                            style={{ padding: "8px", minHeight: "120px" }}/>
                        <div style={{ display: "flex", gap: "10px" }}>
                            <button onClick={lambda { saveRecipe(); }} style={{ padding: "8px 16px", cursor: "pointer" }}>Save</button>
                            <button onClick={lambda { isEditing = False; }} style={{ padding: "8px 16px", cursor: "pointer" }}>Cancel</button>
                        </div>
                        {error and <p style={{ color: "red" }}>{error}</p>}
                    </div>
                </div> if isEditing else
                    <div>
                        <h1>{recipe.title}</h1>
                        <p style={{ color: "#666" }}>By {owner}</p>

                        <h2>Ingredients</h2>
                        <ul>
                            {[<li key={ing}>{ing}</li> for ing in recipe.ingredients]}
                        </ul>

                        <h2>Instructions</h2>
                        <p style={{ whiteSpace: "pre-wrap", lineHeight: "1.6" }}>{recipe.instructions}</p>

                        {isOwner and
                            <div style={{ marginTop: "30px", paddingTop: "20px", borderTop: "1px solid #ddd" }}>
                                <h2>Manage Recipe</h2>
                                <div style={{ display: "flex", gap: "10px", marginBottom: "20px" }}>
                                    <button onClick={lambda { isEditing = True; }} style={{ padding: "8px 16px", cursor: "pointer" }}>Edit</button>
                                    <button onClick={lambda { doDeleteRecipe(); }} style={{ padding: "8px 16px", cursor: "pointer", background: "#fee", color: "#c33" }}>Delete</button>
                                </div>

                                <div style={{ marginTop: "20px", border: "1px solid #ddd", padding: "15px", borderRadius: "4px" }}>
                                    <h3>Share Recipe</h3>
                                    <div style={{ display: "flex", gap: "10px", marginBottom: "10px" }}>
                                        <input placeholder="Username to share with" value={shareUsername}
                                            onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}
                                            style={{ padding: "8px", flex: "1" }}/>
                                        <button onClick={lambda { doShareRecipe(); }} style={{ padding: "8px 16px", cursor: "pointer" }}>Share</button>
                                    </div>
                                    {error and <p style={{ color: "red" }}>{error}</p>}

                                    {len(sharedWith) > 0 and
                                        <div style={{ marginTop: "15px" }}>
                                            <p><strong>Shared with:</strong></p>
                                            <ul style={{ margin: "10px 0" }}>
                                                {[
                                                    <li key={username} style={{ display: "flex", justifyContent: "space-between", alignItems: "center", marginBottom: "8px" }}>
                                                        <span>{username}</span>
                                                        <button onClick={lambda { doUnshareRecipe(username); }} style={{ padding: "4px 8px", cursor: "pointer", fontSize: "12px" }}>Unshare</button>
                                                    </li>
                                                    for username in sharedWith
                                                ]}
                                            </ul>
                                        </div>
                                    }
                                </div>
                            </div>
                        }
                    </div>
                }
            </div>
        }

        {recipe is None and <p>Recipe not found</p>}
    </div>
}