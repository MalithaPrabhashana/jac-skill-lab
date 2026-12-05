import from "@jac/runtime" { Link }
import from store { RecipeSummary, list_shared_with_me }

def:pub SharedPage -> JsxPage {
    has recipes: list[RecipeSummary] = [];

    can with entry {
        load();
    }

    async def load {
        recipes = await list_shared_with_me();
    }

    <div>
        <h1>Shared with me</h1>
        <ul>
            {[
                <li key={r.id}>
                    <Link to={f"/recipes/{r.id}"}>{r.title}</Link>
                    {" (from " + r.owner + ")"}
                </li>
                for r in recipes
            ]}
        </ul>
    </div>
}
