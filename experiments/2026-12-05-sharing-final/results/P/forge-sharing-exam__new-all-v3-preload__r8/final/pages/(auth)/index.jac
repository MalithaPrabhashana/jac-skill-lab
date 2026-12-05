import from "@jac/runtime" { Link, useLocation }
import from store { Recipe, list_recipes, delete_recipe }

def:pub HomePage -> JsxPage {
    has recipes: list[Recipe] = [];
    has username: str = "demo_user";

    loc = useLocation();

    can with [loc.pathname] entry {
        load();
    }

    async def load {
        recipes = await list_recipes(username);
    }

    async def remove(recipe_id: str) {
        ok: bool = False;
        ok = await delete_recipe(recipe_id, username);
        if ok { await load(); }
    }

    <div>
        <h1>Your Recipes</h1>
        {len(recipes) == 0 and <p>No recipes yet. <Link to="/add">Create one!</Link></p>}
        {len(recipes) > 0 and <div>
            {[
                <div key={jid(r)}>
                    <h3>{r.title}</h3>
                    <p>By {r.owner}{r.owner != username and " (shared with you)"}</p>
                    <p>Shared with {len(r.shared_with)} {"user" if len(r.shared_with) == 1 else "users"}</p>
                    <div>
                        <Link to={"/recipes/" + jid(r)}>View</Link>
                        {r.owner == username and <button onClick={lambda { remove(jid(r)); }}>Delete</button>}
                    </div>
                </div>
                for r in recipes
            ]}
        </div>}
    </div>
}
