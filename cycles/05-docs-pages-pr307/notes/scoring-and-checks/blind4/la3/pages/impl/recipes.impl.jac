impl page -> JsxPage {
    has items: list[RecipeSummary] = [];
    has loading: bool = True;
    has load_error: str = "";
    has name: str = "";
    has servings: str = "4";
    has steps: str = "";
    has saving: bool = False;
    has form_error: str = "";
    has search: str = "";

    async def load {
        loading = True;
        load_error = "";
        try {
            items = await recipes();
        } except RemoteError as failure {
            load_error = "Couldn't load your recipes: " + failure.detail;
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    async def create(e: any) {
        e.preventDefault();
        count = parseInt(servings);
        if isNaN(count) or count < 1 {
            form_error = "Servings must be a whole number, 1 or more.";
            return;
        }
        saving = True;
        form_error = "";
        try {
            r: Outcome = await save_recipe("", name, count, steps.split("\n"));
            if r.ok {
                navigate("/recipe/" + r.id);
            } else {
                form_error = r.error;
            }
        } except RemoteError as failure {
            form_error = "Couldn't save: " + failure.detail;
        }
        saving = False;
    }

    wanted = search.strip().lower();
    shown = [r for r in items if wanted == "" or wanted in r.name.lower()];

    return <>
        <div className="page-head">
            <div>
                <h1>Recipes</h1>
                <p
                >Each one's cost per serving and allergens, counted through every recipe it uses.</p>
            </div>
            <div className="actions">
                <Link to="/paste" className="button">Paste a recipe (AI)</Link>
            </div>
        </div>
        <div className="grid-2">
            <section aria-labelledby="mine" className="stack">
                <div className="card-head">
                    <h2 id="mine">Your recipes <span className="muted small">({len(
                                items
                            )})</span></h2>
                    <input
                        type="search"
                        placeholder="Search…"
                        aria-label="Search recipes"
                        style={{"maxWidth": "220px"}}
                        value={search}
                        onInput={lambda (e: any) { search = e.target.value; }}
                    />
                </div>
                <ErrorNote message={load_error} onRetry={load} />
                {<Loading label="Loading your recipes…" />
                    if loading
                    else (
                        <div
                            className="empty"
                        >No recipes yet. Start one with the form, or paste one in.</div>
                            if len(items) == 0
                            else (
                                <div className="empty">No recipe matches "{search}".</div>
                                    if len(shown) == 0
                                    else <div className="recipe-grid">
                                        {[
                                            <Link
                                                key={r.id}
                                                to={"/recipe/" + r.id}
                                                className="card recipe-tile"
                                            >
                                                <h3>{r.name}</h3>
                                                <div className="muted small">{r.servings} {"serving"
                                                        if r.servings == 1
                                                        else "servings"} · {r.uses} {"use"
                                                        if r.uses == 1
                                                        else "uses"}</div>
                                                <div><strong>
                                                        {money(r.cost_per_serving)}
                                                    </strong> <span
                                                        className="muted small"
                                                    >per serving</span></div>
                                                <AllergenChips
                                                    allergens={r.allergens}
                                                    none_label="no allergens"
                                                />
                                            </Link>
                                            for r in shown
                                        ]}
                                    </div>
                            )
                    )}
            </section>
            <section className="card" aria-labelledby="newhead">
                <h2 id="newhead" style={{"marginBottom": "0.85rem"}}>New recipe</h2>
                <form className="form" onSubmit={create}>
                    <label>Name
                        <input
                            value={name}
                            placeholder="e.g. Pizza dough"
                            onInput={lambda (e: any) { name = e.target.value; }}
                        /></label>
                    <label>Servings it makes
                        <input
                            type="number"
                            min="1"
                            step="1"
                            value={servings}
                            onInput={lambda (e: any) { servings = e.target.value; }}
                        /></label>
                    <label>
                        <span>Steps <span className="muted small">(one per line)</span></span>
                        <textarea
                            value={steps}
                            placeholder="Mix the flour and water.\nKnead for 10 minutes."
                            onInput={lambda (e: any) { steps = e.target.value; }}
                        ></textarea>
                    </label>
                    <p className="muted small">You add what it uses on the next page.</p>
                    <ErrorNote message={form_error} />
                    <div className="actions">
                        <button className="primary" type="submit" disabled={saving}>
                            {"Saving…" if saving else "Create recipe"}
                        </button>
                    </div>
                </form>
            </section>
        </div>
    </>;
}
