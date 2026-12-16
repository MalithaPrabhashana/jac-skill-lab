impl money(x: float) -> str {
    return f"{x:,.2f}";
}

impl page -> JsxPage {
    has items: list[RecipeCard] = [];
    has loading: bool = True;
    has load_error: str = "";
    has name: str = "";
    has servings: str = "4";
    has error: str = "";
    has busy: bool = False;
    has query: str = "";

    async def load {
        loading = True;
        load_error = "";
        try {
            items = await list_recipes();
        } except RemoteError as e {
            load_error = e.detail;
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    async def create(e: any) {
        e.preventDefault();
        error = "";
        count = 0;
        try {
            count = int(servings.strip());
        } except ValueError {
            error = "Servings is a whole number, such as 4.";
            return;
        }
        busy = True;
        try {
            made: RecipeDetail = await create_recipe(name, count, []);
            navigate("/recipe/" + made.id);
        } except RemoteError as err {
            error = err.detail;
        }
        busy = False;
    }

    q = query.strip().lower();
    shown = [r for r in items if q == "" or q in r.name.lower()];
    return <section className="page">
        <div className="page-head">
            <div>
                <h1>Recipes</h1>
                <p
                    className="muted"
                >Costs and allergens are worked out through every recipe a dish uses.</p>
            </div>
            <Link to="/import" className="btn-link">Import with AI</Link>
        </div>
        <div className="split">
            <form className="card stack" onSubmit={create} aria-label="New recipe">
                <h2>New recipe</h2>
                <label className="field">
                    <span>Name</span>
                    <input
                        name="name"
                        value={name}
                        placeholder="Tomato sauce"
                        onInput={lambda (e: any) { name = e.target.value; }}
                    />
                </label>
                <label className="field">
                    <span>Servings it makes</span>
                    <input
                        name="servings"
                        inputMode="numeric"
                        value={servings}
                        onInput={lambda (e: any) { servings = e.target.value; }}
                    />
                </label>
                {<p className="alert error" role="alert">{error}</p> if error != "" else None}
                <button className="primary" type="submit" disabled={busy}>
                    {"Creating…" if busy else "Create recipe"}
                </button>
                <p
                    className="hint"
                >Next you add what it uses: ingredients, or other recipes such as a sauce or a dough.</p>
            </form>
            <div className="stack">
                <input
                    className="search"
                    type="search"
                    aria-label="Find a recipe"
                    placeholder="Find a recipe"
                    value={query}
                    onInput={lambda (e: any) { query = e.target.value; }}
                />
                {<p className="muted">Loading your recipes…</p>
                    if loading
                    else (
                        <div className="alert error" role="alert">
                            <span>{load_error}</span>
                            <button className="small" onClick={load}>Retry</button>
                        </div>
                            if load_error != ""
                            else (
                                <div className="empty card">
                                    <p><strong>No recipes yet.</strong></p>
                                    <p
                                        className="muted"
                                    >Create one here, or paste a recipe on the Import page and let AI fill it in.</p>
                                </div>
                                    if len(items) == 0
                                    else (<ul className="list card">
                                        {[
                                            <li key={r.id} className="item recipe-row">
                                                <div className="item-main">
                                                    <Link
                                                        to={"/recipe/" + r.id}
                                                        className="item-name"
                                                    >{r.name}</Link>
                                                    <span className="muted small">
                                                        {f"{r.servings} serving"
                                                            + ("" if r.servings == 1 else "s")
                                                            + f" · uses {r.uses}"
                                                            + (
                                                                f" · used in {r.used_in}"
                                                                    if r.used_in > 0
                                                                    else ""
                                                            )}
                                                    </span>
                                                </div>
                                                <div className="tags">
                                                    {[
                                                        <span key={a} className="tag">{a}</span>
                                                        for a in r.allergens
                                                    ]}
                                                </div>
                                                <div className="num">
                                                    <strong>{money(r.cost_per_serving)}</strong>
                                                    <span className="muted small">per serving</span>
                                                </div>
                                            </li>
                                            for r in shown
                                        ]}
                                        {<li className="item muted">Nothing matches “{query}”.</li>
                                            if len(shown) == 0
                                            else None}
                                    </ul>)
                            )
                    )}
            </div>
        </div>
    </section>;
}
