impl page -> JsxPage {
    has items: list[RecipeSummary] = [];
    has loading: bool = True;
    has load_error: str = "";
    has name: str = "";
    has servings: str = "4";
    has form_error: str = "";
    has saving: bool = False;
    has filter_text: str = "";

    async def load {
        loading = True;
        load_error = "";
        try {
            items = await list_recipes();
        } except RemoteError as err {
            load_error = "Could not load your recipes: " + err.detail;
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    async def create(e: any) {
        e.preventDefault();
        count = parseInt(servings);
        if name.strip() == "" {
            form_error = "Give the recipe a name.";
            return;
        }
        if isNaN(count) or count < 1 {
            form_error = "Servings must be a whole number of 1 or more.";
            return;
        }
        saving = True;
        form_error = "";
        try {
            made: RecipeSummary = await create_recipe(name, count, []);
            navigate("/recipe/" + made.id);
        } except RemoteError as err {
            form_error = err.detail;
        }
        saving = False;
    }

    needle = filter_text.strip().lower();
    shown = [r for r in items if needle == "" or needle in r.name.lower()];

    return <section className="page">
        <div className="page-head row between">
            <div>
                <h1>Recipes</h1>
                <p
                    className="muted"
                >Dishes, and the sauces, doughs and bases they are built from.</p>
            </div>
            <Link to="/paste" className="btn">✨ Paste a recipe</Link>
        </div>
        <form className="card form" onSubmit={create}>
            <h2>Start a recipe</h2>
            <div className="grid-3">
                <label className="field">
                    <span>Name</span>
                    <input
                        name="recipe-name"
                        value={name}
                        placeholder="e.g. Margherita pizza"
                        onInput={lambda (e: any) { name = e.target.value; }}
                    />
                </label>
                <label className="field">
                    <span>Servings it makes</span>
                    <input
                        name="servings"
                        type="number"
                        min="1"
                        step="1"
                        value={servings}
                        onInput={lambda (e: any) { servings = e.target.value; }}
                    />
                </label>
                <div className="field">
                    <span>&nbsp;</span>
                    <button className="btn primary" type="submit" disabled={saving}>
                        {"Creating…" if saving else "Create recipe"}
                    </button>
                </div>
            </div>
            <Notice message={form_error} />
            <p
                className="muted small-print"
            >You add what it uses and its steps on the recipe's page.</p>
        </form>
        <div className="card">
            <div className="row between">
                <h2>Your recipes <span className="count">{len(items)}</span></h2>
                <input
                    className="search"
                    placeholder="Filter…"
                    aria-label="Filter recipes"
                    value={filter_text}
                    onInput={lambda (e: any) { filter_text = e.target.value; }}
                />
            </div>
            {<Loading /> if loading and len(items) == 0 else None}
            <Notice message={load_error} onRetry={load} />
            {<p className="muted empty">No recipes yet. Start one above, or paste one in.</p>
                if not loading and load_error == "" and len(items) == 0
                else None}
            {<div className="table-wrap">
                <table className="table">
                    <thead>
                        <tr>
                            <th>Recipe</th>
                            <th className="num">Servings</th>
                            <th className="num">Cost per serving</th>
                            <th>Allergens</th>
                            <th className="num">Uses</th>
                        </tr>
                    </thead>
                    <tbody>
                        {[
                            <tr key={r.id}>
                                <td data-label="Recipe">
                                    <Link to={"/recipe/" + r.id}><strong>{r.name}</strong></Link>
                                </td>
                                <td data-label="Servings" className="num">{r.servings}</td>
                                <td data-label="Cost per serving" className="num">
                                    {money(r.cost_per_serving)}
                                </td>
                                <td data-label="Allergens">
                                    <AllergenChips items={r.allergens} empty="none" />
                                </td>
                                <td data-label="Uses" className="num">{r.uses}</td>
                            </tr>
                            for r in shown
                        ]}
                    </tbody>
                </table>
            </div>
                if len(shown) > 0
                else None}
        </div>
    </section>;
}
