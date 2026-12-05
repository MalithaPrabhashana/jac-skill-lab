import from "@jac/runtime" { Link }
import from store { Recipe, list_recipes, shared_with_me }

def:pub RecipesPage -> JsxPage {
    has recipes: list[Recipe] = [],
        shared: list[Recipe] = [],
        tab: str = "own";

    can with entry { load(); }

    async def load {
        recipes = await list_recipes();
        shared = await shared_with_me();
    }

    <div>
        <h1>Recipes</h1>
        <div style={{ marginBottom: "20px" }}>
            {tab == "own" and <button onClick={lambda { tab = "shared"; }} style={{ padding: "8px 16px", marginRight: "10px", backgroundColor: "#007bff", color: "white" }}>My Recipes ({len(recipes)})</button>}
            {tab != "own" and <button onClick={lambda { tab = "own"; }} style={{ padding: "8px 16px", marginRight: "10px", backgroundColor: "#ddd" }}>My Recipes ({len(recipes)})</button>}
            {tab == "shared" and <button onClick={lambda { tab = "own"; }} style={{ padding: "8px 16px", backgroundColor: "#007bff", color: "white" }}>Shared with Me ({len(shared)})</button>}
            {tab != "shared" and <button onClick={lambda { tab = "shared"; }} style={{ padding: "8px 16px", backgroundColor: "#ddd" }}>Shared with Me ({len(shared)})</button>}
        </div>

        {tab == "own" and <div>
            {len(recipes) == 0 and <p>No recipes yet. <Link to="/recipe/new">Create one</Link></p>}
            <ul style={{ listStyle: "none", padding: 0 }}>
                {[
                    <li key={jid(r)} style={{ marginBottom: "10px", padding: "10px", border: "1px solid #ddd", borderRadius: "4px" }}>
                        <Link to={"/recipe/" + jid(r)} style={{ textDecoration: "none", color: "#007bff" }}>
                            <strong>{r.title}</strong>
                        </Link>
                        <p style={{ margin: "5px 0 0 0", fontSize: "0.9em", color: "#666" }}>{len(r.ingredients.split("\n"))} ingredients</p>
                    </li>
                    for r in recipes
                ]}
            </ul>
        </div>}

        {tab == "shared" and <div>
            {len(shared) == 0 and <p>No recipes shared with you yet.</p>}
            <ul style={{ listStyle: "none", padding: 0 }}>
                {[
                    <li key={jid(r)} style={{ marginBottom: "10px", padding: "10px", border: "1px solid #ddd", borderRadius: "4px" }}>
                        <Link to={"/recipe/" + jid(r)} style={{ textDecoration: "none", color: "#007bff" }}>
                            <strong>{r.title}</strong>
                        </Link>
                        <p style={{ margin: "5px 0 0 0", fontSize: "0.9em", color: "#666" }}>Shared by another user</p>
                    </li>
                    for r in shared
                ]}
            </ul>
        </div>}
    </div>
}
