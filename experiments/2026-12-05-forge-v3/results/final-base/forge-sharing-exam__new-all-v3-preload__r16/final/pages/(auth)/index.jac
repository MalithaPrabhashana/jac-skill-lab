import from "@jac/runtime" { Link, useNavigate }
import from store { Recipe, list_recipes_for_user, delete_recipe }

def:pub RecipeListPage -> JsxPage {
    has recipes: list[Recipe] = [],
        username: str = "",
        loading: bool = True;

    nav = useNavigate();

    can with entry { load(); }

    async def load {
        username = "testuser";
        recipes = await list_recipes_for_user(username);
        loading = False;
    }

    async def remove_recipe(recipe_id: str) {
        if await delete_recipe(recipe_id, username) {
            await load();
        }
    }

    <div>
        {loading if <div>Loading...</div> else <div>
            <h1>My Recipes</h1>
            <Link to="/new" style={{ display: "inline-block", marginBottom: "20px", padding: "10px 15px", backgroundColor: "#4CAF50", color: "white", textDecoration: "none", borderRadius: "4px" }}>+ New Recipe</Link>

            {len(recipes) == 0 if <p>No recipes yet. <Link to="/new">Create one</Link>!</p> else <div style={{ display: "grid", gap: "15px" }}>
                {[
                    <div key={jid(r)} style={{ border: "1px solid #ddd", padding: "15px", borderRadius: "8px" }}>
                        <Link to={"/recipe/" + jid(r)} style={{ textDecoration: "none", color: "inherit" }}>
                            <h3 style={{ margin: "0 0 10px 0" }}>{r.title}</h3>
                        </Link>
                        <p style={{ margin: "0 0 10px 0", color: "#666" }}>By: {r.owner_username}</p>
                        {len(r.shared_with) > 0 if <p style={{ margin: "0 0 10px 0", fontSize: "0.9em", color: "#999" }}>Shared with: {" ".join(r.shared_with)}</p> else <></>}
                        <div style={{ display: "flex", gap: "10px" }}>
                            <Link to={"/recipe/" + jid(r)} style={{ padding: "5px 10px", backgroundColor: "#2196F3", color: "white", textDecoration: "none", borderRadius: "4px", fontSize: "0.9em" }}>View</Link>
                            {r.owner_username == username if <button onClick={lambda { remove_recipe(jid(r)); }} style={{ padding: "5px 10px", backgroundColor: "#f44336", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontSize: "0.9em" }}>Delete</button> else <></>}
                        </div>
                    </div>
                    for r in recipes
                ]}
            </div>}
        </div>}
    </div>
}
