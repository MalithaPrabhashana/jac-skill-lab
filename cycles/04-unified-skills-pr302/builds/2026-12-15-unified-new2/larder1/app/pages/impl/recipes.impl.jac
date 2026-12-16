impl page -> JsxPage {
    has items: list[RecipeSummary] = [];
    has loading: bool = True;
    has problem: str = "";
    has name: str = "";
    has servings: str = "4";
    has steps: str = "";
    has saving: bool = False;
    has form_problem: str = "";
    has query: str = "";

    async def load {
        loading = True;
        problem = "";
        try {
            items = await list_recipes();
        } except RemoteError as err {
            problem = err.detail;
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    async def save(e: any) {
        e.preventDefault();
        form_problem = "";
        count = parseInt(servings);
        if isNaN(count) {
            form_problem = "Servings is a whole number, such as 4.";
            return;
        }
        saving = True;
        try {
            made: RecipeSummary = await create_recipe(name, count, steps.split("\n"));
            navigate("/recipe/" + made.id);
        } except RemoteError as err {
            form_problem = err.detail;
        }
        saving = False;
    }

    shown = [r for r in items if query.strip().lower() in r.name.lower()];

    return <section>
        <h1>Recipes</h1>
        <form onSubmit={save} className="card stack">
            <h2>New recipe</h2>
            <div className="row wrap">
                <label className="grow">Name
                    <input
                        name="name"
                        value={name}
                        placeholder="Lasagne"
                        onInput={lambda (e: any) { name = e.target.value; }}
                    /></label>
                <label>Servings
                    <input
                        name="servings"
                        className="num"
                        type="number"
                        min="1"
                        value={servings}
                        onInput={lambda (e: any) { servings = e.target.value; }}
                    /></label>
            </div>
            <label>Steps, one per line
                <textarea
                    name="steps"
                    rows={4}
                    value={steps}
                    onInput={lambda (e: any) { steps = e.target.value; }}
                /></label>
            <p className="hint">You add ingredients and other recipes on the recipe's page.</p>
            <ErrorBox message={form_problem} />
            <div>
                <button type="submit" className="primary" disabled={saving}>
                    {"Creating…" if saving else "Create recipe"}
                </button>
            </div>
        </form>
        <div className="row between">
            <h2>{plural(len(items), "recipe")}</h2>
            <input
                className="search"
                placeholder="Search"
                value={query}
                onInput={lambda (e: any) { query = e.target.value; }}
            />
        </div>
        <ErrorBox message={problem} onRetry={load} />
        {<Spinner /> if loading else None}
        {<p className="muted empty">No recipes yet. Create one above, or import one with AI.</p>
            if not loading and len(items) == 0 and problem == ""
            else None}
        <ul className="list">
            {[
                <li key={r.id} className="item">
                    <div className="grow">
                        <Link to={"/recipe/" + r.id}><strong>{r.name}</strong></Link>
                        <div className="muted small">
                            {plural(r.servings, "serving")
                                + " · "
                                + money(r.per_serving)
                                + " per serving"
                                + (
                                    " · used in " + plural(r.used_in, "recipe")
                                        if r.used_in > 0
                                        else ""
                                )}
                        </div>
                    </div>
                    <AllergenTags items={r.allergens} none_text="No allergens" />
                </li>
                for r in shown
            ]}
        </ul>
    </section>;
}
