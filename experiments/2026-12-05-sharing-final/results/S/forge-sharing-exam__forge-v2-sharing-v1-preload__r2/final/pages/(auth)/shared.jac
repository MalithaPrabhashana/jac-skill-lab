import from "@jac/runtime" { Link }
import from store { Recipe, shared_with_me }

def:pub SharedPage -> JsxPage {
    has recipes: list[Recipe] = [];

    can with entry { load(); }

    async def load {
        recipes = await shared_with_me();
    }

    <div>
        <h1>Recipes Shared with Me</h1>
        {recipes and len(recipes) > 0 and <div>
            <p>You have access to {len(recipes)} shared recipe(s)</p>
            <ul>
                {[
                    <li key={jid(r)}>
                        <Link to={"/recipes/" + jid(r)}>
                            {r.title}
                        </Link>
                    </li>
                    for r in recipes
                ]}
            </ul>
        </div>}
        {not recipes or len(recipes) == 0 and <p>No recipes have been shared with you yet.</p>}
    </div>
}
