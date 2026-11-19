"""Form page for creating a new recipe."""

import from 'react-router-dom' { useNavigate }
import from recipes { CreateRecipe }

def:pub NewRecipePage -> JsxElement {
    has title: str = "",
        ingredients: str = "",
        steps: str = "";

    goTo = useNavigate();

    async def save(e: FormEvent) -> None;

    <div
        style={{
            "maxWidth": "600px",
            "margin": "2rem auto",
            "padding": "0 1rem",
            "fontFamily": "system-ui, -apple-system, sans-serif"
        }}
    >
        <h1>New recipe</h1>
        <form
            onSubmit={save}
            style={{"display": "flex", "flexDirection": "column", "gap": "0.75rem"}}
        >
            <input
                type="text"
                value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                placeholder="Title"
                style={{"padding": "0.6rem", "border": "1px solid #ddd", "borderRadius": "6px"}}
            />
            <input
                type="text"
                value={ingredients}
                onChange={lambda (e: ChangeEvent) { ingredients = e.target.value; }}
                placeholder="Ingredients (comma separated)"
                style={{"padding": "0.6rem", "border": "1px solid #ddd", "borderRadius": "6px"}}
            />
            <textarea
                value={steps}
                onChange={lambda (e: ChangeEvent) { steps = e.target.value; }}
                placeholder="Steps"
                rows={6}
                style={{"padding": "0.6rem", "border": "1px solid #ddd", "borderRadius": "6px"}}
            />
            <button
                type="submit"
                style={{
                    "padding": "0.6rem 1.2rem",
                    "backgroundColor": "#4CAF50",
                    "color": "white",
                    "border": "none",
                    "borderRadius": "6px",
                    "cursor": "pointer"
                }}
            >
                Save
            </button>
        </form>
    </div>
}

impl NewRecipePage.save(e: FormEvent) -> None {
    e.preventDefault();
    if not title.strip() {
        return;
    }
    ingredientList = [part.strip() for part in ingredients.split(",") if part.strip()];
    result = root spawn CreateRecipe(title=title, ingredients=ingredientList, steps=steps);
    created = result.reports[0];
    goTo(f"/recipes/{created.id}");
}
