"""Recipe list page: every recipe title, linked to its detail page."""

import from 'react-router-dom' { Link }
import from recipes { Recipe, ListRecipes }

def:pub HomePage -> JsxElement {
    has recipes: list[Recipe] = [];

    can with entry {
        loadRecipes();
    }

    async def loadRecipes -> None;

    <div
        style={{
            "maxWidth": "600px",
            "margin": "2rem auto",
            "padding": "0 1rem",
            "fontFamily": "system-ui, -apple-system, sans-serif"
        }}
    >
        <h1>Recipes</h1>
        <ul>
            {[
                <li key={r.id}><Link to={f"/recipes/{r.id}"}>{r.title}</Link></li>
                for r in recipes
            ]}
        </ul>
    </div>
}

impl HomePage.loadRecipes -> None {
    result = root spawn ListRecipes();
    recipes = result.reports;
}
