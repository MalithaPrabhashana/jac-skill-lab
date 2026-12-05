import from "@jac/runtime" { Link, useNavigate }
import from store { Recipe, list_my_recipes, get_shared_recipes }

def:pub Home -> JsxPage {
    has my_recipes: list[Recipe] = [],
        shared_recipes: list[Recipe] = [];

    can with entry { load(); }

    async def load {
        my_recipes = await list_my_recipes();
        shared_recipes = await get_shared_recipes();
    }

    nav = useNavigate();

    <div>
        <h1>Recipe Box</h1>

        <section>
            <h2>My Recipes</h2>
            <button onClick={lambda { nav("/add"); }}>+ Add Recipe</button>
            {my_recipes and <ul>
                {[
                    <li key={jid(r)}>
                        <Link to={"/recipe/" + jid(r)}>{r.title}</Link>
                    </li>
                    for r in my_recipes
                ]}
            </ul> or <p>No recipes yet</p>}
        </section>

        <section>
            <h2>Shared with Me</h2>
            {shared_recipes and <ul>
                {[
                    <li key={jid(r)}>
                        <Link to={"/shared/" + jid(r)}>{r.title}</Link>
                    </li>
                    for r in shared_recipes
                ]}
            </ul> or <p>No shared recipes</p>}
        </section>
    </div>
}
