import from "@jac/runtime" { Link, useNavigate }
import from store { ensure_profile, list_recipes_with_owner, get_username, RecipeWithOwner }

def:pub Home -> JsxPage {
    has recipes: list[RecipeWithOwner] = [],
        username: str = "";

    can with entry { load(); }

    async def load {
        await ensure_profile(username);
        recipes = await list_recipes_with_owner();
        username = await get_username();
    }

    <div style={{"maxWidth": "800px", "margin": "20px auto", "fontFamily": "sans-serif", "padding": "0 20px"}}>
        <h1>My Recipes</h1>
        {len(recipes) == 0 and <p>No recipes yet. Create one to get started!</p>}
        <div style={{"display": "grid", "gridTemplateColumns": "repeat(auto-fill, minmax(250px, 1fr))", "gap": "15px"}}>
            {[
                <Link to={f"/recipe/{jid(r.id)}"} key={r.id} style={{"textDecoration": "none", "color": "inherit"}}>
                    <div style={{"border": "1px solid #ddd", "padding": "15px", "borderRadius": "8px", "cursor": "pointer", "transition": "box-shadow 0.2s", "hover": {"boxShadow": "0 2px 8px rgba(0,0,0,0.1)"}}}>
                        <h3>{r.title}</h3>
                        <p style={{"color": "#666", "fontSize": "14px"}}>by {r.owner}{r.is_shared and " (shared)"}</p>
                    </div>
                </Link>
                for r in recipes
            ]}
        </div>
    </div>
}
