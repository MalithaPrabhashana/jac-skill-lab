import from "@jac/runtime" { Link }
import from store { Recipe, list_my_recipes, list_shared_with_me }

def:pub RecipesPage -> JsxPage {
    has my_recipes: list[Recipe] = [],
        shared_recipes: list[Recipe] = [],
        username: str = "user",
        loading: bool = True;

    can with entry { load(); }

    async def load {
        loading = True;
        my_recipes = await list_my_recipes(username);
        shared_recipes = await list_shared_with_me(username);
        loading = False;
    }

    <div style={{ fontFamily: "system-ui, sans-serif", maxWidth: "1000px", margin: "20px auto" }}>
        {loading and <p>Loading...</p>}
        
        {(loading == False) and len(my_recipes) > 0 and <div>
            <h2>My Recipes</h2>
            <ul style={{ listStyle: "none", padding: 0 }}>
                {[
                    <li key={jid(r)} style={{ marginBottom: "10px", padding: "10px", border: "1px solid #ddd", borderRadius: "4px" }}>
                        <Link to={"/recipe/" + jid(r)} style={{ textDecoration: "none", color: "#0066cc", fontSize: "18px" }}>{r.title}</Link>
                        <p style={{ margin: "5px 0", fontSize: "14px", color: "#666" }}>By you</p>
                    </li>
                    for r in my_recipes
                ]}
            </ul>
        </div>}

        {(loading == False) and len(shared_recipes) > 0 and <div>
            <h2 style={{ marginTop: "30px" }}>Shared With Me</h2>
            <ul style={{ listStyle: "none", padding: 0 }}>
                {[
                    <li key={jid(r)} style={{ marginBottom: "10px", padding: "10px", border: "1px solid #ddd", borderRadius: "4px" }}>
                        <Link to={"/recipe/" + jid(r)} style={{ textDecoration: "none", color: "#0066cc", fontSize: "18px" }}>{r.title}</Link>
                        <p style={{ margin: "5px 0", fontSize: "14px", color: "#666" }}>Shared by {r.owner_username}</p>
                    </li>
                    for r in shared_recipes
                ]}
            </ul>
        </div>}

        {(loading == False) and len(my_recipes) == 0 and len(shared_recipes) == 0 and <div>
            <p style={{ color: "#666" }}>No recipes yet. <Link to="/add">Create one!</Link></p>
        </div>}
    </div>
}
