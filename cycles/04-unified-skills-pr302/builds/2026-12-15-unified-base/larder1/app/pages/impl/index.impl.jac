impl page -> JsxPage {
    has recipes: list[RecipeSummary] = [];
    has loading: bool = True;
    has problem: str = "";
    has name: str = "";
    has servings: str = "4";
    has form_problem: str = "";
    has saving: bool = False;
    has search: str = "";

    async def load {
        loading = True;
        problem = "";
        try {
            recipes = await list_recipes();
        } except RemoteError as err {
            problem = "Couldn't load your recipes: " + err.detail;
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    async def create(e: any) {
        e.preventDefault();
        form_problem = "";
        count = 0;
        try {
            count = int(servings.strip());
        } except Exception {
            form_problem = "Servings must be a whole number.";
            return;
        }
        saving = True;
        try {
            made: RecipeSummary = await create_recipe(name, count, []);
            saving = False;
            navigate("/recipe/" + made.id);
            return;
        } except RemoteError as err {
            form_problem = err.detail;
        }
        saving = False;
    }

    needle = search.strip().lower();
    shown = [r for r in recipes if needle == "" or needle in r.name.lower()];

    return <div className="page">
        <div className="page-head">
            <div>
                <h1>Recipes</h1>
                <p
                    className="muted"
                >Everything you cook, costed per serving, with every allergen however deep.</p>
            </div>
            <Link to="/paste" className="btn ai">✨ Import with AI</Link>
        </div>
        <div className="two-col">
            <form className="card stack" onSubmit={create}>
                <h2>New recipe</h2>
                <label className="field">Name
                    <input
                        value={name}
                        placeholder="Tomato sauce"
                        onInput={lambda (e: any) { name = e.target.value; }}
                    /></label>
                <label className="field">Servings it makes
                    <input
                        inputMode="numeric"
                        value={servings}
                        onInput={lambda (e: any) { servings = e.target.value; }}
                    /></label>
                <ErrorBox message={form_problem} />
                <button className="btn primary" type="submit" disabled={saving}>
                    {"Creating…" if saving else "Create recipe"}
                </button>
                <p
                    className="muted small"
                >You add ingredients, other recipes and steps on the recipe's page.</p>
            </form>
            <section className="card">
                <div className="row spread">
                    <h2>Your recipes <span className="count">{len(recipes)}</span></h2>
                    <input
                        className="search"
                        placeholder="Search"
                        value={search}
                        onInput={lambda (e: any) { search = e.target.value; }}
                    />
                </div>
                <ErrorBox message={problem} onRetry={load} />
                {<Spinner /> if loading and len(recipes) == 0 else None}
                {<p
                    className="empty"
                >No recipes yet. Create one, or paste one in with AI import.</p>
                    if not loading and len(recipes) == 0 and problem == ""
                    else None}
                <ul className="list">
                    {[
                        <li key={r.id} className="list-row">
                            <div className="grow">
                                <div className="title">
                                    <Link to={"/recipe/" + r.id}>{r.name}</Link>
                                </div>
                                <div className="muted small">{money(
                                        r.cost_per_serving
                                    )} per serving · makes {r.servings} · uses {r.uses}{(
                                        " · used in " + str(r.used_in)
                                    )
                                        if r.used_in > 0
                                        else ""}</div>
                            </div>
                            <div className="chips">
                                {[
                                    <span key={a} className="chip allergen">{a}</span>
                                    for a in r.allergens
                                ]}
                                {<span className="chip plain">no allergens</span>
                                    if len(r.allergens) == 0
                                    else None}
                            </div>
                        </li>
                        for r in shown
                    ]}
                </ul>
            </section>
        </div>
    </div>;
}
