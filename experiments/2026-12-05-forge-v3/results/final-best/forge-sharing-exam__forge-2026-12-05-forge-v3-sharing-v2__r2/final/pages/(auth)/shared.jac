import from "@jac/runtime" { Link }
import from store { Recipe, list_shared_recipes }

def:pub SharedPage -> JsxPage {
    has recipes: list[tuple[Recipe, str]] = [];

    styles = {
        "container": {"padding": "2rem", "maxWidth": "1200px", "margin": "0 auto"},
        "header": {"marginBottom": "2rem"},
        "recipeGrid": {"display": "grid", "gridTemplateColumns": "repeat(auto-fill, minmax(280px, 1fr))", "gap": "1.5rem"},
        "empty": {"gridColumn": "1 / -1", "textAlign": "center", "color": "#636e72", "fontSize": "1.1rem", "padding": "2rem"},
        "recipeCard": {"backgroundColor": "white", "borderRadius": "8px", "overflow": "hidden", "boxShadow": "0 2px 4px rgba(0, 0, 0, 0.1)", "padding": "1.5rem", "display": "flex", "flexDirection": "column"},
        "cardHeader": {"marginBottom": "1rem"},
        "cardTitle": {"margin": "0 0 0.5rem 0", "fontSize": "1.25rem", "color": "#2d3436"},
        "sharedBy": {"fontSize": "0.85rem", "color": "#636e72", "fontStyle": "italic"},
        "cardPreview": {"margin": "0 0 1rem 0", "color": "#636e72", "overflow": "hidden", "textOverflow": "ellipsis", "display": "block", "whiteSpace": "nowrap"},
        "cardFooter": {"marginTop": "auto"},
        "viewBtn": {"width": "100%", "padding": "0.75rem", "backgroundColor": "#0984e3", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "1rem"},
    };

    can with entry { load(); }

    async def load {
        recipes = await list_shared_recipes();
    }

    <div style={styles["container"]}>
        <div style={styles["header"]}>
            <h1>Recipes Shared with Me</h1>
        </div>

        <div style={styles["recipeGrid"]}>
            {len(recipes) == 0 and <p style={styles["empty"]}>No recipes have been shared with you yet.</p>}
            {len(recipes) > 0 and [
                <div key={jid(r[0])} style={styles["recipeCard"]}>
                    <div style={styles["cardHeader"]}>
                        <h3 style={styles["cardTitle"]}>{r[0].title}</h3>
                        <span style={styles["sharedBy"]}>from {r[1]}</span>
                    </div>
                    <p style={styles["cardPreview"]}>
                        {r[0].ingredients.split("\n")[0] if r[0].ingredients else ""}
                    </p>
                    <div style={styles["cardFooter"]}>
                        <button onClick={lambda {
                            window.location.href = "about:blank";
                            window.open("data:text/plain," + encodeURIComponent(r[0].title + "\n\nIngredients:\n" + r[0].ingredients + "\n\nInstructions:\n" + r[0].instructions), "_blank");
                        }} style={styles["viewBtn"]}>View Full Recipe</button>
                    </div>
                </div>
                for r in recipes
            ]}
        </div>
    </div>
}
