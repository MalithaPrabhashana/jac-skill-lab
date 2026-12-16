impl page -> JsxPage {
    has items: list[RecipeSummary] = [];
    has loading: bool = True;
    has load_error: str = "";
    has name: str = "";
    has servings: str = "4";
    has steps: str = "";
    has saving: bool = False;
    has form_error: str = "";
    has query: str = "";

    async def load {
        loading = True;
        load_error = "";
        try {
            items = await list_recipes();
        } except RemoteError as e {
            load_error = problem(e);
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    async def create(e: any) {
        e.preventDefault();
        count: int = parseInt(servings);
        if name.strip() == "" {
            form_error = "Give the recipe a name.";
            return;
        }
        if isNaN(count) or count < 1 {
            form_error = "Servings must be a whole number, 1 or more.";
            return;
        }
        saving = True;
        form_error = "";
        try {
            made = await create_recipe(name, count, steps.split("\n"));
            navigate("/recipe/" + made.id);
        } except RemoteError as err {
            form_error = problem(err);
        }
        saving = False;
    }

    shown = [r for r in items if query.strip().lower() in r.name.lower()];

    return <div className="stack-lg">
        <div className="page-head">
            <div>
                <h1>Recipes</h1>
                <p
                    className="muted"
                >A recipe can use ingredients and other recipes, such as a sauce or a dough.</p>
            </div>
            <Link to="/import" className="btn">✨ Import with AI</Link>
        </div>
        <div className="cols">
            <section className="card stack">
                <div className="row spread">
                    <h2>{len(items)} recipe{("" if len(items) == 1 else "s")}</h2>
                    <input
                        className="search"
                        placeholder="Search…"
                        value={query}
                        onInput={lambda (e: any) { query = e.target.value; }}
                    />
                </div>
                <ErrorBox message={load_error} onRetry={load} />
                {<Spinner />
                    if loading and len(items) == 0
                    else (
                        <p className="empty">No recipes yet. Start one, or import one with AI.</p>
                            if len(items) == 0 and load_error == ""
                            else <ul className="list">
                                {[
                                    <li key={r.id} className="list-item">
                                        <div className="stack" style={{"gap": "0.25rem"}}>
                                            <Link to={"/recipe/" + r.id}>{r.name}</Link>
                                            <span className="muted">{r.servings} serving{(
                                                    "" if r.servings == 1 else "s"
                                                )} · {r.uses} item{(
                                                    "" if r.uses == 1 else "s"
                                                )} used</span>
                                            <Chips names={r.allergens} empty="no allergens" />
                                        </div>
                                        <div className="stat" style={{"textAlign": "right"}}>
                                            <span className="strong">
                                                {money(r.cost_per_serving)}
                                            </span>
                                            <span className="muted hint">per serving</span>
                                        </div>
                                    </li>
                                    for r in shown
                                ]}
                            </ul>
                    )}
            </section>
            <form className="card stack" onSubmit={create}>
                <h2>New recipe</h2>
                <label className="field">
                    <span>Name</span>
                    <input
                        value={name}
                        placeholder="Tomato sauce"
                        onInput={lambda (e: any) { name = e.target.value; }}
                    />
                </label>
                <label className="field">
                    <span>Servings it makes</span>
                    <input
                        type="number"
                        min="1"
                        step="1"
                        value={servings}
                        onInput={lambda (e: any) { servings = e.target.value; }}
                    />
                </label>
                <label className="field">
                    <span>Steps, one per line</span>
                    <textarea
                        value={steps}
                        placeholder="Soften the onion\nAdd the tomatoes and simmer"
                        onInput={lambda (e: any) { steps = e.target.value; }}
                    />
                </label>
                <p className="hint">You add what it uses on the recipe's page.</p>
                {<div className="alert" role="alert">{form_error}</div>
                    if form_error != ""
                    else None}
                <button className="btn primary" type="submit" disabled={saving}>
                    {("Creating…" if saving else "Create recipe")}
                </button>
            </form>
        </div>
    </div>;
}
