impl page -> JsxPage {
    has items: list[RecipeSummary] = [];
    has loading: bool = True;
    has load_error: str = "";
    has creating: bool = False;
    has name: str = "";
    has servings: str = "4";
    has steps: str = "";
    has saving: bool = False;
    has problem: str = "";
    has query: str = "";

    async def load {
        loading = True;
        load_error = "";
        try {
            found: list[RecipeSummary] = await list_recipes();
            items = found;
        } except RemoteError as err {
            load_error = f"Couldn't load your recipes: {err.detail}";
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
            problem = "Servings must be a whole number of at least 1.";
            return;
        }
        saving = True;
        problem = "";
        try {
            done: Outcome = await create_recipe(name, count, steps.split("\n"));
            if done.ok {
                navigate("/recipe/" + done.id);
            } else {
                problem = done.error;
            }
        } except RemoteError as err {
            problem = f"Couldn't save: {err.detail}";
        }
        saving = False;
    }

    shown = [r for r in items if query.strip().lower() in r.name.lower()];
    return <section className="page">
        <div className="row between">
            <div className="page-head">
                <h1>Recipes</h1>
                <p className="muted">Dishes, and the sauces and doughs inside them.</p>
            </div>
            <div className="row center">
                <Link to="/import" className="btn">✨ Paste a recipe</Link>
                <button className="btn primary" onClick={lambda { creating = not creating; }}>
                    {"Close" if creating else "New recipe"}
                </button>
            </div>
        </div>
        {<form className="card stack" onSubmit={create}>
            <h2>New recipe</h2>
            <div className="row wrap">
                <label className="field grow">Name
                        <input
                        value={name}
                        placeholder="Lasagne"
                        onInput={lambda (e: any) { name = e.target.value; }}
                    /></label>
                <label className="field">Servings
                        <input
                        type="number"
                        min="1"
                        value={servings}
                        onInput={lambda (e: any) { servings = e.target.value; }}
                    /></label>
            </div>
            <label className="field">Steps, one per line
                    <textarea
                    rows={5}
                    value={steps}
                    placeholder="Make the sauce.\nLayer and bake for 40 minutes."
                    onInput={lambda (e: any) { steps = e.target.value; }}
                /></label>
            <p className="hint">You'll add ingredients and other recipes on the next page.</p>
            {<div className="error-box" role="alert">{problem}</div> if problem != "" else None}
            <div className="row">
                <button type="submit" className="btn primary" disabled={saving}>
                    {"Saving…" if saving else "Create recipe"}
                </button>
            </div>
        </form>
            if creating
            else None}
        {<Spinner />
            if loading
            else (
                <ErrorBox message={load_error} onRetry={load} />
                    if load_error != ""
                    else (
                        <div className="card">
                            <p
                                className="empty"
                            >No recipes yet. Create one, or paste one and let AI read it.</p>
                        </div>
                            if len(items) == 0
                            else <div className="stack">
                                <input
                                    className="search"
                                    placeholder="Search recipes"
                                    value={query}
                                    onInput={lambda (e: any) { query = e.target.value; }}
                                />
                                <div className="recipe-grid">
                                    {[
                                        <Link
                                            key={r.id}
                                            to={"/recipe/" + r.id}
                                            className="card recipe-card"
                                        >
                                            <h3>{r.name}</h3>
                                            <div className="row between">
                                                <span
                                                    className="muted small"
                                                >{r.servings} serving{""
                                                        if r.servings == 1
                                                        else "s"} · {r.uses} use{""
                                                        if r.uses == 1
                                                        else "s"}</span>
                                                <span className="strong">
                                                    {money(r.cost_per_serving)}
                                                    <span className="muted small"> / serving</span>
                                                </span>
                                            </div>
                                            <AllergenChips
                                                allergens={r.allergens}
                                                empty="No allergens"
                                            />
                                            {<span
                                                className="muted small"
                                            >Used in {r.used_by} recipe{""
                                                    if r.used_by == 1
                                                    else "s"}</span>
                                                if r.used_by > 0
                                                else None}
                                        </Link>
                                        for r in shown
                                    ]}
                                </div>
                            </div>
                    )
            )}
    </section>;
}
