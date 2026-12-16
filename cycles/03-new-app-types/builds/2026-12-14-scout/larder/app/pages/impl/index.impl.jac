impl page -> JsxPage {
    has recipes: list[RecipeSummary] = [];
    has loading: bool = True;
    has failure: str = "";
    has name: str = "";
    has servings: str = "4";
    has problem: str = "";
    has creating: bool = False;
    has filter: str = "";

    async def load {
        loading = True;
        failure = "";
        try {
            got: list[RecipeSummary] = await list_recipes();
            recipes = got;
        } except RemoteError as err {
            failure = f"Couldn't load your recipes: {err.detail}";
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    async def create(e: any) {
        e.preventDefault();
        problem = "";
        count = parseInt(servings);
        if isNaN(count) or count < 1 {
            problem = "Servings must be a whole number of at least 1.";
            return;
        }
        creating = True;
        try {
            done: Outcome = await save_recipe("", name, count, []);
            if done.ok {
                navigate(f"/recipe/{done.id}");
            } else {
                problem = done.message;
            }
        } except RemoteError as err {
            problem = f"Couldn't create it: {err.detail}";
        }
        creating = False;
    }

    shown = [r for r in recipes if filter.strip().lower() in r.name.lower()];

    cards = <Spinner label="Loading your recipes…" />
        if loading
        else (
            <ErrorBox message={failure} onRetry={load} />
                if failure != ""
                else (
                    <p className="empty">No recipes yet. Create one above, or <Link
                            to="/paste"
                        >paste a recipe</Link> and let AI read it.</p>
                        if len(recipes) == 0
                        else <div className="grid">
                            {[
                                <Link
                                    key={r.id}
                                    to={f"/recipe/{r.id}"}
                                    className="card recipe-card"
                                >
                                    <div className="row between">
                                        <h3>{r.name}</h3>
                                        <span className="pill">{r.servings} serving{""
                                                if r.servings == 1
                                                else "s"}</span>
                                    </div>
                                    <div className="row between center">
                                        <span><b>{money(r.cost_per_serving)}</b> <span
                                                className="muted"
                                            >per serving</span></span>
                                        <span className="muted">{r.uses} item{""
                                                if r.uses == 1
                                                else "s"}{f" · in {r.used_in}"
                                                if r.used_in > 0
                                                else ""}</span>
                                    </div>
                                    <AllergenTags names={r.allergens} />
                                </Link>
                                for r in shown
                            ]}
                        </div>
                )
        );

    return <section className="stack">
        <div className="head">
            <h1>Recipes</h1>
            <p
                className="muted"
            >Every dish and every base it is built from: sauces, doughs, stocks.</p>
        </div>
        <form className="card row wrap" onSubmit={create}>
            <label className="field grow">New recipe
                <input
                    value={name}
                    placeholder="e.g. Lasagne, Béchamel sauce, Pizza dough"
                    onInput={lambda (e: any) { name = e.target.value; }}
                /></label>
            <label className="field">Servings
                <input
                    className="small"
                    type="number"
                    min="1"
                    value={servings}
                    onInput={lambda (e: any) { servings = e.target.value; }}
                /></label>
            <button className="btn primary" type="submit" disabled={creating}>
                {"Creating…" if creating else "Create recipe"}
            </button>
        </form>
        {<div className="error-box" role="alert">{problem}</div> if problem != "" else None}
        <div className="row between">
            <h2>{len(recipes)} recipe{"" if len(recipes) == 1 else "s"}</h2>
            <input
                className="search"
                placeholder="Filter…"
                value={filter}
                onInput={lambda (e: any) { filter = e.target.value; }}
            />
        </div>
        {cards}
    </section>;
}
