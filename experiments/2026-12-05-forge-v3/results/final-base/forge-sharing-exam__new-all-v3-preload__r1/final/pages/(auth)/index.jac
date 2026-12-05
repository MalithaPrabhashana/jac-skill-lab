import from "@jac/runtime" { useLocation }
import from store { Recipe, Share, add_recipe, list_my_recipes, update_recipe, delete_recipe, share_recipe, list_shared_recipes, unshare_recipe }
import from state { currentUsername }

def:pub RecipeBox -> JsxPage {
    has recipes: list[Recipe] = [],
        shared_with_me: list[Share] = [],
        username: str = "",
        view: str = "own",
        new_title: str = "",
        new_ingredients: str = "",
        new_instructions: str = "",
        edit_id: str = "",
        edit_title: str = "",
        edit_ingredients: str = "",
        edit_instructions: str = "",
        share_recipe_id: str = "",
        share_username: str = "",
        message: str = "";

    loc = useLocation();

    can with [loc.pathname] entry { load(); }

    async def load {
        recipes = await list_my_recipes();
        username = currentUsername;
        shared_with_me = await list_shared_recipes(username);
    }

    async def addRecipe(e: FormEvent) {
        e.preventDefault();
        if not new_title.strip() or not new_ingredients.strip() or not new_instructions.strip() {
            message = "Please fill in all fields";
            return;
        }
        made: Recipe | None = None;
        made = await add_recipe(new_title, new_ingredients, new_instructions);
        if made is None {
            message = "Failed to add recipe";
            return;
        }
        message = "Recipe added!";
        new_title = "";
        new_ingredients = "";
        new_instructions = "";
        await load();
    }

    async def doDeleteRecipe(recipe_id: str) {
        ok: bool = False;
        ok = await delete_recipe(recipe_id);
        if ok {
            message = "Recipe deleted";
            await load();
        }
    }

    async def doUpdateRecipe(recipe_id: str) {
        if not edit_title.strip() or not edit_ingredients.strip() or not edit_instructions.strip() {
            message = "Please fill in all fields";
            return;
        }
        ok: bool = False;
        ok = await update_recipe(recipe_id, edit_title, edit_ingredients, edit_instructions);
        if ok {
            message = "Recipe updated!";
            edit_id = "";
            await load();
        }
    }

    async def doShareRecipe(recipe_id: str) {
        if not share_username.strip() {
            message = "Please enter a username";
            return;
        }
        recipe_to_share: Recipe | None = None;
        for r in recipes {
            if jid(r) == recipe_id {
                recipe_to_share = r;
                break;
            }
        }
        if recipe_to_share is None {
            message = "Recipe not found";
            return;
        }
        ok: bool = False;
        ok = await share_recipe(recipe_id, username, share_username, recipe_to_share.title, recipe_to_share.ingredients, recipe_to_share.instructions);
        if ok {
            message = "Recipe shared!";
            share_recipe_id = "";
            share_username = "";
        } else {
            message = "Failed to share recipe";
        }
    }

    <div style={{ padding: "2rem", maxWidth: "1200px", margin: "0 auto" }}>
        <div style={{ display: "flex", gap: "1rem", marginBottom: "2rem", borderBottom: "2px solid #ecf0f1", paddingBottom: "1rem" }}>
            {(view == "own" and <button
                onClick={lambda { view = "own"; }}
                style={{ padding: "0.75rem 1.5rem", backgroundColor: "#3498db", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontWeight: "bold" }}
            >
                My Recipes
            </button>) or (view != "own" and <button
                onClick={lambda { view = "own"; }}
                style={{ padding: "0.75rem 1.5rem", backgroundColor: "#ecf0f1", color: "#2c3e50", border: "none", borderRadius: "4px", cursor: "pointer", fontWeight: "bold" }}
            >
                My Recipes
            </button>)}

            {(view == "shared" and <button
                onClick={lambda { view = "shared"; }}
                style={{ padding: "0.75rem 1.5rem", backgroundColor: "#3498db", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontWeight: "bold" }}
            >
                Shared With Me
            </button>) or (view != "shared" and <button
                onClick={lambda { view = "shared"; }}
                style={{ padding: "0.75rem 1.5rem", backgroundColor: "#ecf0f1", color: "#2c3e50", border: "none", borderRadius: "4px", cursor: "pointer", fontWeight: "bold" }}
            >
                Shared With Me
            </button>)}
        </div>

        {message and <div style={{ padding: "1rem", backgroundColor: "#d5f4e6", color: "#27ae60", borderRadius: "4px", marginBottom: "1rem" }}>{message}</div>}

        {view == "own" and <div>
            <h2 style={{ color: "#2c3e50", marginBottom: "1.5rem" }}>Add a New Recipe</h2>
            <form onSubmit={addRecipe} style={{ marginBottom: "2rem", backgroundColor: "white", padding: "1.5rem", borderRadius: "8px", boxShadow: "0 2px 4px rgba(0,0,0,0.05)" }}>
                <div style={{ marginBottom: "1rem" }}>
                    <label style={{ display: "block", marginBottom: "0.5rem", fontWeight: "bold", color: "#2c3e50" }}>Recipe Title</label>
                    <input
                        type="text"
                        placeholder="e.g., Chocolate Chip Cookies"
                        value={new_title}
                        onChange={lambda (e: ChangeEvent) { new_title = e.target.value; }}
                        style={{ width: "100%", padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box" }}
                    />
                </div>
                <div style={{ marginBottom: "1rem" }}>
                    <label style={{ display: "block", marginBottom: "0.5rem", fontWeight: "bold", color: "#2c3e50" }}>Ingredients</label>
                    <textarea
                        placeholder="One ingredient per line"
                        value={new_ingredients}
                        onChange={lambda (e: ChangeEvent) { new_ingredients = e.target.value; }}
                        style={{ width: "100%", padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box", minHeight: "120px", fontFamily: "inherit" }}
                    />
                </div>
                <div style={{ marginBottom: "1rem" }}>
                    <label style={{ display: "block", marginBottom: "0.5rem", fontWeight: "bold", color: "#2c3e50" }}>Instructions</label>
                    <textarea
                        placeholder="Step-by-step instructions"
                        value={new_instructions}
                        onChange={lambda (e: ChangeEvent) { new_instructions = e.target.value; }}
                        style={{ width: "100%", padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box", minHeight: "120px", fontFamily: "inherit" }}
                    />
                </div>
                <button type="submit" style={{ padding: "0.75rem 1.5rem", backgroundColor: "#27ae60", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontWeight: "bold" }}>
                    Add Recipe
                </button>
            </form>

            <h2 style={{ color: "#2c3e50", marginBottom: "1.5rem" }}>My Recipes</h2>
            {len(recipes) > 0 and <div>
                {[
                    <div key={jid(r)} style={{ backgroundColor: "white", padding: "1.5rem", marginBottom: "1rem", borderRadius: "8px", boxShadow: "0 2px 4px rgba(0,0,0,0.05)", borderLeft: "4px solid #3498db" }}>
                        {edit_id == jid(r) and <div>
                            <div style={{ marginBottom: "1rem" }}>
                                <label style={{ display: "block", marginBottom: "0.5rem", fontWeight: "bold" }}>Title</label>
                                <input
                                    type="text"
                                    value={edit_title}
                                    onChange={lambda (e: ChangeEvent) { edit_title = e.target.value; }}
                                    style={{ width: "100%", padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box" }}
                                />
                            </div>
                            <div style={{ marginBottom: "1rem" }}>
                                <label style={{ display: "block", marginBottom: "0.5rem", fontWeight: "bold" }}>Ingredients</label>
                                <textarea
                                    value={edit_ingredients}
                                    onChange={lambda (e: ChangeEvent) { edit_ingredients = e.target.value; }}
                                    style={{ width: "100%", padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box", minHeight: "120px", fontFamily: "inherit" }}
                                />
                            </div>
                            <div style={{ marginBottom: "1rem" }}>
                                <label style={{ display: "block", marginBottom: "0.5rem", fontWeight: "bold" }}>Instructions</label>
                                <textarea
                                    value={edit_instructions}
                                    onChange={lambda (e: ChangeEvent) { edit_instructions = e.target.value; }}
                                    style={{ width: "100%", padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box", minHeight: "120px", fontFamily: "inherit" }}
                                />
                            </div>
                            <div style={{ display: "flex", gap: "0.5rem" }}>
                                <button onClick={lambda { doUpdateRecipe(jid(r)); }} style={{ flex: 1, padding: "0.75rem", backgroundColor: "#27ae60", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}>
                                    Save
                                </button>
                                <button onClick={lambda { edit_id = ""; }} style={{ flex: 1, padding: "0.75rem", backgroundColor: "#95a5a6", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}>
                                    Cancel
                                </button>
                            </div>
                        </div>}
                        {edit_id != jid(r) and <div>
                            <h3 style={{ color: "#2c3e50", marginBottom: "0.5rem" }}>{r.title}</h3>
                            <div style={{ marginBottom: "1rem" }}>
                                <strong>Ingredients:</strong>
                                <pre style={{ backgroundColor: "#f8f9fa", padding: "0.75rem", borderRadius: "4px", overflow: "auto", whiteSpace: "pre-wrap", wordWrap: "break-word" }}>{r.ingredients}</pre>
                            </div>
                            <div style={{ marginBottom: "1rem" }}>
                                <strong>Instructions:</strong>
                                <pre style={{ backgroundColor: "#f8f9fa", padding: "0.75rem", borderRadius: "4px", overflow: "auto", whiteSpace: "pre-wrap", wordWrap: "break-word" }}>{r.instructions}</pre>
                            </div>
                            <div style={{ display: "flex", gap: "0.5rem", flexWrap: "wrap" }}>
                                <button
                                    onClick={lambda { edit_id = jid(r); edit_title = r.title; edit_ingredients = r.ingredients; edit_instructions = r.instructions; }}
                                    style={{ padding: "0.5rem 1rem", backgroundColor: "#3498db", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}
                                >
                                    Edit
                                </button>
                                <button
                                    onClick={lambda { share_recipe_id = jid(r); share_username = ""; }}
                                    style={{ padding: "0.5rem 1rem", backgroundColor: "#f39c12", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}
                                >
                                    Share
                                </button>
                                <button
                                    onClick={lambda { doDeleteRecipe(jid(r)); }}
                                    style={{ padding: "0.5rem 1rem", backgroundColor: "#e74c3c", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}
                                >
                                    Delete
                                </button>
                            </div>
                            {share_recipe_id == jid(r) and <div style={{ marginTop: "1rem", padding: "1rem", backgroundColor: "#ecf0f1", borderRadius: "4px" }}>
                                <input
                                    type="text"
                                    placeholder="Username to share with"
                                    value={share_username}
                                    onChange={lambda (e: ChangeEvent) { share_username = e.target.value; }}
                                    style={{ width: "100%", padding: "0.5rem", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box", marginBottom: "0.5rem" }}
                                />
                                <div style={{ display: "flex", gap: "0.5rem" }}>
                                    <button
                                        onClick={lambda { doShareRecipe(jid(r)); }}
                                        style={{ flex: 1, padding: "0.5rem", backgroundColor: "#27ae60", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}
                                    >
                                        Share
                                    </button>
                                    <button
                                        onClick={lambda { share_recipe_id = ""; }}
                                        style={{ flex: 1, padding: "0.5rem", backgroundColor: "#95a5a6", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}
                                    >
                                        Cancel
                                    </button>
                                </div>
                            </div>}
                        </div>}
                    </div>
                    for r in recipes
                ]}
            </div>}
            {len(recipes) == 0 and <p style={{ color: "#7f8c8d" }}>No recipes yet. Add one above!</p>}
        </div>}

        {view == "shared" and <div>
            <h2 style={{ color: "#2c3e50", marginBottom: "1.5rem" }}>Recipes Shared With Me</h2>
            {len(shared_with_me) > 0 and <div>
                {[
                    <div key={s.recipe_id + s.owner} style={{ backgroundColor: "white", padding: "1.5rem", marginBottom: "1rem", borderRadius: "8px", boxShadow: "0 2px 4px rgba(0,0,0,0.05)", borderLeft: "4px solid #27ae60" }}>
                        <h3 style={{ color: "#2c3e50", marginBottom: "0.5rem" }}>{s.title}</h3>
                        <p style={{ color: "#7f8c8d", marginBottom: "1rem", fontSize: "0.9rem" }}>Shared by: <strong>{s.owner}</strong></p>
                        <div style={{ marginBottom: "1rem" }}>
                            <strong>Ingredients:</strong>
                            <pre style={{ backgroundColor: "#f8f9fa", padding: "0.75rem", borderRadius: "4px", overflow: "auto", whiteSpace: "pre-wrap", wordWrap: "break-word" }}>{s.ingredients}</pre>
                        </div>
                        <div style={{ marginBottom: "1rem" }}>
                            <strong>Instructions:</strong>
                            <pre style={{ backgroundColor: "#f8f9fa", padding: "0.75rem", borderRadius: "4px", overflow: "auto", whiteSpace: "pre-wrap", wordWrap: "break-word" }}>{s.instructions}</pre>
                        </div>
                    </div>
                    for s in shared_with_me
                ]}
            </div>}
            {len(shared_with_me) == 0 and <p style={{ color: "#7f8c8d" }}>No recipes have been shared with you yet.</p>}
        </div>}
    </div>
}
