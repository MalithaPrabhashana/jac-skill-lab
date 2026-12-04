import from "@jac/runtime" { Link }
import from store { Recipe, list_recipes }

def:pub Home -> JsxPage {
    has recipes: list[Recipe] = [],
        username: str = "user",
        loading: bool = True;

    can with entry { load(); }

    async def load {
        loading = True;
        recipes = await list_recipes(username);
        loading = False;
    }

    if loading {
        return <p>Loading recipes...</p>;
    }
    return <div style={{"fontFamily": "sans-serif"}}>
        <h1>My Recipes</h1>
        {len(recipes) == 0 and <p>No recipes yet. <Link to="/add">Add one!</Link></p>}
        {len(recipes) > 0 and <ul style={{"listStyle": "none", "padding": "0"}}>
            {[
                <li key={jid(r)} style={{"marginBottom": "15px", "padding": "10px", "border": "1px solid #ddd", "borderRadius": "4px"}}>
                    <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                        <div>
                            <h3 style={{"margin": "0 0 5px 0"}}><Link to={"/recipe/" + jid(r)}>{r.title}</Link></h3>
                            <p style={{"margin": "0", "color": "#666", "fontSize": "0.9em"}}>
                                {"Your recipe" if r.owner == username else "Shared by " + r.owner}
                            </p>
                        </div>
                    </div>
                </li>
                for r in recipes
            ]}
        </ul>}
    </div>;
}
