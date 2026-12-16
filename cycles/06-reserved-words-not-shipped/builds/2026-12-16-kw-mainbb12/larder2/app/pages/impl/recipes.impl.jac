impl page -> JsxPage {
    has items: list[RecipeSummary] = [];
    has loading: bool = True;
    has error: str = "";
    has name: str = "";
    has servings: str = "4";
    has saving: bool = False;
    has form_error: str = "";
    has search: str = "";

    async def load {
        loading = True;
        error = "";
        try {
            items = await list_recipes();
        } except RemoteError as e {
            error = "Couldn't load your recipes: " + e.detail;
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    async def create(e: any) {
        e.preventDefault();
        n = int(servings) if servings.strip().isdigit() else 0;
        if name.strip() == "" {
            form_error = "Give the recipe a name.";
            return;
        }
        if n < 1 {
            form_error = "Servings must be a whole number of 1 or more.";
            return;
        }
        saving = True;
        form_error = "";
        try {
            made = await create_recipe(name, n, []);
            navigate("/recipe/" + made.id);
        } except RemoteError as err {
            form_error = err.detail;
        }
        saving = False;
    }

    words = search.strip().lower();
    shown = [r for r in items if words == "" or words in r.name.lower()];

    return <section>
        <div className="page-head">
            <div><h1>Recipes</h1><p>Dishes, and the sauces and doughs that go into them.</p></div>
            <Link to="/import">
                <button className="primary" tabIndex={-1}>Import with AI</button>
            </Link>
        </div>
        <div className="card">
            <h2>New recipe</h2>
            <form onSubmit={create} className="row" style={{"alignItems": "flex-end"}}>
                <label className="field" style={{"flex": "2 1 220px"}}>
                    Name
                    <input
                        value={name}
                        placeholder="e.g. Tomato sauce"
                        onInput={lambda (e: any) { name = e.target.value; }}
                    /></label>
                <label className="field" style={{"flex": "0 1 110px"}}>
                    Servings
                    <input
                        type="number"
                        min="1"
                        step="1"
                        value={servings}
                        onInput={lambda (e: any) { servings = e.target.value; }}
                    /></label>
                <button type="submit" className="primary" disabled={saving}>
                    {"Creating…" if saving else "Create"}
                </button>
            </form>
            {<div className="notice error" role="alert" style={{"marginTop": "0.75rem"}}>
                {form_error}
            </div>
                if form_error != ""
                else None}
        </div>
        <div className="card">
            <div className="spread" style={{"marginBottom": "0.5rem"}}>
                <h2>{f"All recipes ({len(items)})"}</h2>
                <input
                    type="search"
                    placeholder="Search"
                    aria-label="Search recipes"
                    value={search}
                    onInput={lambda (e: any) { search = e.target.value; }}
                />
            </div>
            <ErrorNote message={error} onRetry={load} />
            {<Loading />
                if loading
                else (
                    <p className="empty">
                        {"No recipes yet. Create one above, or import one with AI."
                            if len(items) == 0
                            else "No recipe matches."}
                    </p>
                        if len(shown) == 0
                        else <div className="table-wrap">
                            <table>
                                <thead>
                                    <tr>
                                        <th>Recipe</th>
                                        <th className="num">Serves</th>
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
                                                <div className="muted small">
                                                    {f"{r.uses} item(s)"}
                                                    {f" · used in {r.used_in}"
                                                        if r.used_in > 0
                                                        else ""}
                                                </div>
                                            </td>
                                            <td className="num">{r.servings}</td>
                                            <td className="num">{money(r.cost_per_serving)}</td>
                                            <td>
                                                <AllergenTags
                                                    allergens={r.allergens}
                                                    none_text="none"
                                                />
                                            </td>
                                        </tr>
                                        for r in shown
                                    ]}
                                </tbody>
                            </table>
                        </div>
                )}
        </div>
    </section>;
}
