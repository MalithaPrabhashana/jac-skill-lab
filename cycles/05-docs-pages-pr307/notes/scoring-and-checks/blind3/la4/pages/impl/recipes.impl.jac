impl page -> JsxPage {
    has items: list[RecipeSummary] = [];
    has loading: bool = True;
    has problem: str = "";
    has name: str = "";
    has servings: str = "4";
    has formProblem: str = "";
    has busy: bool = False;
    has search: str = "";

    async def load {
        loading = True;
        problem = "";
        try {
            items = await list_recipes();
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
        count = int(float(servings.strip() or "0"));
        if name.strip() == "" {
            formProblem = "Give the recipe a name.";
            return;
        }
        if count < 1 {
            formProblem = "A recipe makes at least 1 serving.";
            return;
        }
        busy = True;
        formProblem = "";
        try {
            made = await create_recipe(name, count, []);
            navigate("/recipe/" + made);
        } except RemoteError as err {
            formProblem = err.detail;
        }
        busy = False;
    }

    shown = [r for r in items if search.strip().lower() in r.name.lower()];
    return <section className="page">
        <div className="page-head">
            <div>
                <h1>Recipes</h1>
                <p
                    className="muted"
                >A recipe uses ingredients and other recipes. Costs and allergens follow every level down.</p>
            </div>
        </div>
        <div className="card">
            <h2>New recipe</h2>
            <form className="form-row" onSubmit={create}>
                <label className="field grow">
                    <span>Name</span>
                    <input
                        value={name}
                        placeholder="e.g. Béchamel sauce"
                        onInput={lambda (e: any) { name = e.target.value; }}
                    />
                </label>
                <label className="field">
                    <span>Servings</span>
                    <input
                        type="number"
                        min="1"
                        value={servings}
                        onInput={lambda (e: any) { servings = e.target.value; }}
                    />
                </label>
                <button type="submit" className="btn btn-primary" disabled={busy}>
                    {"Creating…" if busy else "Create"}
                </button>
            </form>
            {<ErrorBox message={formProblem} /> if formProblem != "" else None}
        </div>
        <div className="card">
            <div className="card-head">
                <h2>Your recipes <span className="count">{len(items)}</span></h2>
                <input
                    className="search"
                    type="search"
                    placeholder="Search"
                    aria-label="Search recipes"
                    value={search}
                    onInput={lambda (e: any) { search = e.target.value; }}
                />
            </div>
            {<Spinner label="Loading your recipes…" /> if loading else None}
            {<ErrorBox message={problem} retry={load} /> if problem != "" else None}
            {<p className="empty">No recipes yet. Create one above.</p>
                if not loading and problem == "" and len(items) == 0
                else None}
            {<p className="empty">No recipe matches “{search}”.</p>
                if len(items) > 0 and len(shown) == 0
                else None}
            <ul className="tiles">
                {[
                    <li key={r.id}>
                        <Link to={"/recipe/" + r.id} className="tile">
                            <strong className="tile-title">{r.name}</strong>
                            <span className="tile-meta">
                                <span className="price">{money(r.cost_per_serving)}</span>
                                <span className="muted"> per serving · makes {r.servings}</span>
                            </span>
                            <span className="chips">
                                {[<span key={a} className="chip">{a}</span> for a in r.allergens]}
                                {<span className="chip chip-quiet">no allergens</span>
                                    if len(r.allergens) == 0
                                    else None}
                            </span>
                            {<span className="muted small">Nothing added yet</span>
                                if r.uses == 0
                                else None}
                        </Link>
                    </li>
                    for r in shown
                ]}
            </ul>
        </div>
    </section>;
}
