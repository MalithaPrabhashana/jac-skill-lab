import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Recipe, get_recipe, share_recipe, unshare_recipe }

def:pub RecipePage -> JsxPage {
    has recipe: Recipe | None = None,
        shareUsername: str = "",
        shareError: str = "",
        shareSuccess: str = "",
        loading: bool = True;

    styles = {
        "container": {"padding": "2rem", "maxWidth": "800px", "margin": "0 auto"},
        "backLink": {"display": "inline-block", "marginBottom": "1rem", "color": "#0984e3", "textDecoration": "none", "cursor": "pointer"},
        "card": {"backgroundColor": "white", "padding": "2rem", "borderRadius": "8px", "boxShadow": "0 2px 4px rgba(0, 0, 0, 0.1)"},
        "title": {"marginTop": "0", "marginBottom": "2rem", "fontSize": "2rem", "color": "#2d3436"},
        "section": {"marginBottom": "2rem", "borderBottom": "1px solid #f0f0f0", "paddingBottom": "2rem"},
        "sectionTitle": {"marginTop": "0", "marginBottom": "1rem", "fontSize": "1.25rem", "color": "#636e72"},
        "preformatted": {"backgroundColor": "#f5f5f5", "padding": "1rem", "borderRadius": "4px", "overflow": "auto", "whiteSpace": "pre-wrap", "wordWrap": "break-word"},
        "shareForm": {"display": "flex", "gap": "0.5rem"},
        "input": {"flex": 1, "padding": "0.75rem", "border": "1px solid #dfe6e9", "borderRadius": "4px", "fontSize": "1rem"},
        "shareBtn": {"padding": "0.75rem 1.5rem", "backgroundColor": "#00b894", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "1rem", "fontWeight": "bold"},
        "error": {"color": "#d63031", "marginTop": "0.5rem"},
        "success": {"color": "#00b894", "marginTop": "0.5rem"},
        "loading": {"padding": "2rem", "textAlign": "center", "color": "#636e72"},
        "notFound": {"padding": "2rem", "textAlign": "center", "color": "#d63031"},
    };

    params = useParams();
    recipeId: str = params["id"];
    nav = useNavigate();

    can with [recipeId] entry { load(); }

    async def load {
        recipe = await get_recipe(recipeId);
        loading = False;
        if recipe is None { nav("/"); }
    }

    async def handleShare(e: FormEvent) {
        e.preventDefault();
        shareError = "";
        shareSuccess = "";
        if not shareUsername.strip() {
            shareError = "Username required";
            return;
        }
        ok: bool = False;
        ok = await share_recipe(recipeId, shareUsername);
        if not ok {
            shareError = "Could not share with this user";
            return;
        }
        shareSuccess = "Recipe shared!";
        shareUsername = "";
    }

    <div>
        {loading and <div style={styles["loading"]}>Loading...</div>}
        {not loading and recipe is None and <div style={styles["notFound"]}>Recipe not found</div>}
        {not loading and recipe is not None and <div style={styles["container"]}>
            <Link to="/" style={styles["backLink"]}>← Back to Recipes</Link>

            <div style={styles["card"]}>
                <h1 style={styles["title"]}>{recipe.title}</h1>

                <div style={styles["section"]}>
                    <h2 style={styles["sectionTitle"]}>Ingredients</h2>
                    {recipe.ingredients and <pre style={styles["preformatted"]}>{recipe.ingredients}</pre>}
                </div>

                <div style={styles["section"]}>
                    <h2 style={styles["sectionTitle"]}>Instructions</h2>
                    {recipe.instructions and <pre style={styles["preformatted"]}>{recipe.instructions}</pre>}
                </div>

                <div style={styles["section"]}>
                    <h2 style={styles["sectionTitle"]}>Share Recipe</h2>
                    <form onSubmit={handleShare} style={styles["shareForm"]}>
                        <input placeholder="Username to share with" value={shareUsername}
                            onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}
                            style={styles["input"]}/>
                        <button type="submit" style={styles["shareBtn"]}>Share</button>
                    </form>
                    {shareError and <p style={styles["error"]}>{shareError}</p>}
                    {shareSuccess and <p style={styles["success"]}>{shareSuccess}</p>}
                </div>
            </div>
        </div>}
    </div>
}
