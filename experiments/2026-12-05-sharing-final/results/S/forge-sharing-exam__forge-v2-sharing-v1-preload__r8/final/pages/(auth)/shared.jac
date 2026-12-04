import from "@jac/runtime" { Link }
import from store { RecipeSummary, shared_with_me, get_shared_recipe }

def:pub SharedPage -> JsxPage {
    has recipes: list[RecipeSummary] = [],
        viewingRecipe: any = None,
        viewingRecipeId: str = "";

    can with entry { load(); }

    async def load {
        recipes = await shared_with_me();
    }

    async def viewRecipe(recipeId: str) {
        viewingRecipeId = recipeId;
        viewingRecipe = await get_shared_recipe(recipeId);
    }

    <>
        {<div>
            <h1>Shared with Me</h1>
            {len(recipes) == 0 and <p>No recipes shared with you yet.</p>}

            <ul style={{"listStyle": "none", "padding": "0"}}>
                {[
                    <li key={r.id} style={{"marginBottom": "15px", "padding": "15px", "border": "1px solid #ddd", "borderRadius": "5px"}}>
                        <h2 style={{"margin": "0 0 5px 0"}}>{r.title}</h2>
                        <p style={{"margin": "0 0 10px 0", "color": "#666", "fontSize": "14px"}}>Shared by: {r.owner}</p>
                        <button onClick={lambda { viewRecipe(r.id); }} style={{"padding": "8px 15px", "cursor": "pointer", "color": "#0066cc", "backgroundColor": "transparent", "border": "none"}}>View Recipe</button>
                    </li>
                    for r in recipes
                ]}
            </ul>
        </div> if viewingRecipe is None else <div style={{"maxWidth": "600px", "margin": "0 auto"}}>
            <button onClick={lambda { viewingRecipe = None; }} style={{"marginBottom": "15px", "padding": "8px 15px", "cursor": "pointer"}}>← Back</button>

            <h1>{viewingRecipe.title}</h1>

            <div style={{"marginBottom": "30px"}}>
                <h2>Ingredients</h2>
                <ul>
                    {[
                        <li key={ing}>{ing}</li>
                        for ing in [i for i in viewingRecipe.ingredients.split("\n") if i.strip()]
                    ]}
                </ul>
            </div>

            <div style={{"marginBottom": "30px"}}>
                <h2>Instructions</h2>
                <ol>
                    {[
                        <li key={instr}>{instr}</li>
                        for instr in [i for i in viewingRecipe.instructions.split("\n") if i.strip()]
                    ]}
                </ol>
            </div>

            <p style={{"color": "#666", "fontStyle": "italic"}}>This recipe is read-only</p>
        </div>}
    </>
}
