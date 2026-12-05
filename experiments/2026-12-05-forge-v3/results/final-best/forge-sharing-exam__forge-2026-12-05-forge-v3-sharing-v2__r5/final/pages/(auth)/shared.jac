import from "@jac/runtime" { Link }
import from store { Recipe, get_shared_with_me }

def:pub SharedPage -> JsxPage {
    has recipes: list[Recipe] = [];

    can with entry { load(); }

    async def load {
        recipes = await get_shared_with_me();
    }

    <div className="container">
        <h1>Shared with Me</h1>

        {len(recipes) == 0 and <div className="card empty-card">
            <p>No recipes shared with you yet</p>
        </div>}

        <div className="recipe-grid">
            {[
                <div key={jid(r)} className="recipe-card">
                    <h3>{r.title}</h3>
                    <p><strong>Ingredients:</strong> {len(r.ingredients)} items</p>
                    <p><strong>Instructions:</strong> {len(r.instructions)} characters</p>
                    <details className="recipe-details">
                        <summary>View Recipe</summary>
                        <div className="recipe-content">
                            <h4>Ingredients</h4>
                            <ul>
                                {[<li key={i}>{r.ingredients[i]}</li> for i in range(len(r.ingredients))]}
                            </ul>
                            <h4>Instructions</h4>
                            <p className="instructions">{r.instructions}</p>
                        </div>
                    </details>
                </div>
                for r in recipes
            ]}
        </div>
    </div>
}
