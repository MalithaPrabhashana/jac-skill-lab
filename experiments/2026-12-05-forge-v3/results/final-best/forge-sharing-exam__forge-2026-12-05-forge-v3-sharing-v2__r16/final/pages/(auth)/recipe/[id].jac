import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Recipe, get_recipe, update_recipe, delete_recipe, share_recipe, unshare_recipe }

def:pub RecipePage -> JsxPage {
    has recipe: Recipe | None = None,
        editing: bool = False,
        title: str = "",
        ingredients: str = "",
        instructions: str = "",
        shareUsername: str = "",
        sharedWith: list[str] = [],
        error: str = "",
        successMsg: str = "";

    params = useParams();
    recipeId: str = params["id"];
    nav = useNavigate();

    can with [recipeId] entry { load(); }

    async def load {
        recipe = await get_recipe(recipeId);
        if recipe is not None {
            title = recipe.title;
            ingredients = recipe.ingredients;
            instructions = recipe.instructions;
        }
    }

    async def save_edit {
        error = "";
        if not title.strip() {
            error = "Title is required";
            return;
        }
        ok: bool = False;
        ok = await update_recipe(recipeId, title, ingredients, instructions);
        if not ok {
            error = "Failed to update recipe";
            return;
        }
        editing = False;
        successMsg = "Recipe updated!";
        await load();
    }

    async def delete_it {
        if not confirm("Are you sure you want to delete this recipe?") { return; }
        ok: bool = False;
        ok = await delete_recipe(recipeId);
        if not ok {
            error = "Failed to delete recipe";
            return;
        }
        nav("/");
    }

    async def share {
        error = "";
        if not shareUsername.strip() {
            error = "Please enter a username";
            return;
        }
        ok: bool = False;
        ok = await share_recipe(recipeId, shareUsername);
        if not ok {
            error = "Failed to share recipe. User may not exist.";
            return;
        }
        successMsg = "Recipe shared with " + shareUsername + "!";
        shareUsername = "";
    }

    async def unshare {
        for i in range(len(sharedWith)) {
            if len(sharedWith[i]) > 0 {
                ok: bool = False;
                ok = await unshare_recipe(recipeId, sharedWith[i]);
                if ok {
                    sharedWith.pop(i);
                }
                break;
            }
        }
    }

    <>
        {recipe is None and <div style={{ padding: "20px" }}>
            <p style={{ color: "red" }}>Recipe not found</p>
            <Link to="/" style={{ color: "#0066cc", textDecoration: "none" }}>Back to recipes</Link>
        </div>}
        {recipe is not None and <div style={{ maxWidth: "800px", margin: "0 auto", padding: "20px" }}>
            {not editing and <div>
                <h1 style={{ marginBottom: "20px" }}>{title}</h1>

                <div style={{ marginBottom: "30px" }}>
                    <h2 style={{ marginBottom: "10px" }}>Ingredients</h2>
                    <ul>
                        {[
                            <li key={i} style={{ marginBottom: "5px" }}>{ingredients.split(chr(10))[i]}</li>
                            for i in range(len(ingredients.split(chr(10)))) if ingredients.split(chr(10))[i].strip()
                        ]}
                    </ul>
                </div>

                <div style={{ marginBottom: "30px" }}>
                    <h2 style={{ marginBottom: "10px" }}>Instructions</h2>
                    <div style={{ whiteSpace: "pre-wrap", lineHeight: "1.6" }}>{instructions}</div>
                </div>

                <div style={{ marginBottom: "30px", border: "1px solid #ddd", padding: "15px", borderRadius: "8px", backgroundColor: "#f9f9f9" }}>
                    <h3 style={{ marginBottom: "10px" }}>Share Recipe</h3>
                    <div style={{ display: "flex", gap: "10px", marginBottom: "10px" }}>
                        <input type="text" placeholder="Username" value={shareUsername}
                            onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}
                            style={{ flex: 1, padding: "8px", boxSizing: "border-box" }}/>
                        <button onClick={lambda { share(); }} style={{ padding: "8px 16px", backgroundColor: "#0066cc", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}>
                            Share
                        </button>
                    </div>
                    {error and <p style={{ color: "red", margin: "5px 0" }}>{error}</p>}
                    {successMsg and <p style={{ color: "green", margin: "5px 0" }}>{successMsg}</p>}
                </div>

                <div style={{ display: "flex", gap: "10px" }}>
                    <button onClick={lambda { editing = True; }} style={{ padding: "10px 20px", backgroundColor: "#FF9800", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}>
                        Edit
                    </button>
                    <button onClick={lambda { delete_it(); }} style={{ padding: "10px 20px", backgroundColor: "#f44336", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}>
                        Delete
                    </button>
                    <Link to="/" style={{ padding: "10px 20px", backgroundColor: "#ccc", color: "black", border: "none", borderRadius: "4px", textDecoration: "none", display: "inline-block" }}>
                        Back
                    </Link>
                </div>
            </div>}

            {editing and <div>
                <h2 style={{ marginBottom: "20px" }}>Edit Recipe</h2>
                <div style={{ marginBottom: "15px" }}>
                    <label style={{ display: "block", marginBottom: "5px", fontWeight: "bold" }}>Title</label>
                    <input type="text" value={title}
                        onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                        style={{ width: "100%", padding: "8px", boxSizing: "border-box", marginBottom: "10px" }}/>
                </div>
                <div style={{ marginBottom: "15px" }}>
                    <label style={{ display: "block", marginBottom: "5px", fontWeight: "bold" }}>Ingredients</label>
                    <textarea value={ingredients}
                        onChange={lambda (e: ChangeEvent) { ingredients = e.target.value; }}
                        style={{ width: "100%", padding: "8px", boxSizing: "border-box", marginBottom: "10px", minHeight: "100px", fontFamily: "monospace" }}/>
                </div>
                <div style={{ marginBottom: "15px" }}>
                    <label style={{ display: "block", marginBottom: "5px", fontWeight: "bold" }}>Instructions</label>
                    <textarea value={instructions}
                        onChange={lambda (e: ChangeEvent) { instructions = e.target.value; }}
                        style={{ width: "100%", padding: "8px", boxSizing: "border-box", marginBottom: "10px", minHeight: "100px", fontFamily: "monospace" }}/>
                </div>
                {error and <p style={{ color: "red", marginBottom: "15px" }}>{error}</p>}
                <div style={{ display: "flex", gap: "10px" }}>
                    <button onClick={lambda { save_edit(); }} style={{ padding: "10px 20px", backgroundColor: "#4CAF50", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}>
                        Save
                    </button>
                    <button onClick={lambda { editing = False; }} style={{ padding: "10px 20px", backgroundColor: "#ccc", color: "black", border: "none", borderRadius: "4px", cursor: "pointer" }}>
                        Cancel
                    </button>
                </div>
            </div>}
        </div>}
    }</>
}
