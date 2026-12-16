impl page -> JsxPage {
    has items: list[RecipeSummary] = [];
    has loading: bool = True;
    has problem: str = "";
    has name: str = "";
    has servings: str = "4";
    has formProblem: str = "";
    has saving: bool = False;
    has filter: str = "";

    async def load {
        loading = True;
        problem = "";
        try {
            items = await list_recipes();
        } except RemoteError as err {
            problem = f"Couldn't load your recipes: {err.detail}";
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    async def create(e: any) {
        e.preventDefault();
        count = 0;
        try {
            count = int(servings.strip());
        } except Exception {
            formProblem = "Servings must be a whole number.";
            return;
        }
        saving = True;
        formProblem = "";
        try {
            made: RecipeView = await save_recipe("", name, count, []);
            navigate("/recipe/" + made.id);
        } except RemoteError as err {
            formProblem = err.detail;
        }
        saving = False;
    }

    shown = [r for r in items if filter.strip().lower() in r.name.lower()];

    return <div>
        <div className="page-head">
            <div>
                <h1>Recipes</h1>
                <p
                    className="sub"
                >What each dish costs per serving and every allergen in it, however deep.</p>
            </div>
            <Link to="/import" className="btn">Paste a recipe with AI</Link>
        </div>
        <div className="grid-2">
            <section className="card">
                <div className="spread" style={{"marginBottom": "0.5rem"}}>
                    <h2 style={{"margin": 0}}>{len(items)} recipe{""
                            if len(items) == 1
                            else "s"}</h2>
                    <input
                        placeholder="Search"
                        aria-label="Search recipes"
                        value={filter}
                        onInput={lambda (e: any) { filter = e.target.value; }}
                    />
                </div>
                <Problem message={problem} onRetry={load} />
                {<Loading /> if loading else None}
                {<p
                    className="empty"
                >No recipes yet. Start one with the form, or paste one on the Import page.</p>
                    if not loading and len(items) == 0 and problem == ""
                    else None}
                {<div className="table-wrap">
                    <table className="list">
                        <thead>
                            <tr>
                                <th>Recipe</th>
                                <th className="num">Per serving</th>
                                <th>Allergens</th>
                            </tr>
                        </thead>
                        <tbody>
                            {[
                                <tr key={r.id}>
                                    <td>
                                        <Link to={"/recipe/" + r.id}>
                                            <strong>{r.name}</strong>
                                        </Link>
                                        <div
                                            className="muted"
                                            style={{"fontSize": "0.8rem"}}
                                        >{r.servings} serving{""
                                                if r.servings == 1
                                                else "s"} · uses {r.uses} item{""
                                                if r.uses == 1
                                                else "s"}</div>
                                    </td>
                                    <td className="num">{money(r.cost_per_serving)}</td>
                                    <td><Allergens names={r.allergens} empty="none" /></td>
                                </tr>
                                for r in shown
                            ]}
                        </tbody>
                    </table>
                </div>
                    if len(shown) > 0
                    else None}
            </section>
            <section className="card">
                <h2>New recipe</h2>
                <form className="stack" onSubmit={create}>
                    <label className="field">Name
                        <input
                            value={name}
                            placeholder="e.g. Tomato sauce"
                            onInput={lambda (e: any) { name = e.target.value; }}
                        /></label>
                    <label className="field">Servings it makes
                        <input
                            value={servings}
                            inputMode="numeric"
                            onInput={lambda (e: any) { servings = e.target.value; }}
                        /></label>
                    {<div className="notice error" role="alert">{formProblem}</div>
                        if formProblem != ""
                        else None}
                    <div>
                        <button type="submit" className="primary" disabled={saving}>
                            {"Creating…" if saving else "Create recipe"}
                        </button>
                    </div>
                    <p
                        className="muted"
                        style={{"margin": 0, "fontSize": "0.85rem"}}
                    >You add its ingredients, the recipes it uses and its steps on the next page.</p>
                </form>
            </section>
        </div>
    </div>;
}
