impl page -> JsxPage {
    has items: list[RecipeSummary] = [];
    has loading: bool = True;
    has load_error: str = "";
    has name: str = "";
    has servings: str = "4";
    has saving: bool = False;
    has form_error: str = "";
    has filter: str = "";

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

    async def create(e: any) {
        e.preventDefault();
        count = parseInt(servings);
        if name.strip() == "" {
            form_error = "Give the recipe a name.";
            return;
        }
        if isNaN(count) or count < 1 {
            form_error = "A recipe makes at least 1 serving.";
            return;
        }
        saving = True;
        form_error = "";
        try {
            made = await save_recipe("", name, count, []);
            navigate(f"/recipe/{made.id}");
        } except RemoteError as err {
            form_error = err.detail;
        }
        saving = False;
    }

    async can with entry {
        await load();
    }

    needle = filter.strip().lower();
    shown = [r for r in items if needle == "" or needle in r.name.lower()];

    return <div className="page">
        <div className="page-head">
            <h1>Recipes</h1>
            <p
                className="muted"
            >A recipe can use ingredients and other recipes, like a sauce or a dough.</p>
        </div>
        <div className="grid-2">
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
                {<div className="error" role="alert">{form_error}</div>
                    if form_error != ""
                    else None}
                <button className="btn primary" type="submit" disabled={saving}>
                    {"Creating…" if saving else "Create recipe"}
                </button>
                <p className="hint">Or <Link
                        to="/import"
                    >paste a recipe</Link> and let AI fill it in.</p>
            </form>
            <section className="card">
                <div className="row between">
                    <h2>{f"Your recipes ({len(items)})"}</h2>
                    <input
                        className="search"
                        placeholder="Filter…"
                        value={filter}
                        onInput={lambda (e: any) { filter = e.target.value; }}
                    />
                </div>
                {<Spinner /> if loading and len(items) == 0 else None}
                <ErrorBox message={load_error} onRetry={load} />
                {<Empty>No recipes yet. Create one, or import one from text.</Empty>
                    if not loading and load_error == "" and len(items) == 0
                    else None}
                <ul className="list">
                    {[
                        <li key={r.id} className="item">
                            <div className="grow">
                                <Link to={f"/recipe/{r.id}"} className="title">{r.name}</Link>
                                <div className="muted small">{money(
                                        r.cost_per_serving
                                    )} a serving · makes {r.servings} · uses {r.uses}</div>
                            </div>
                            <div className="chips">
                                {[<span key={a} className="tag">{a}</span> for a in r.allergens]}
                            </div>
                        </li>
                        for r in shown
                    ]}
                </ul>
            </section>
        </div>
    </div>;
}
