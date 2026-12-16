impl page -> JsxPage {
    has items: list[RecipeSummary] = [];
    has loading: bool = True;
    has load_error: str = "";
    has name: str = "";
    has servings: str = "4";
    has steps: str = "";
    has form_error: str = "";
    has saving: bool = False;
    has search: str = "";

    async def load {
        loading = True;
        load_error = "";
        try {
            items = await list_recipes();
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
        form_error = "";
        count = 0;
        try {
            count = int(servings.strip());
        } except Exception {
            form_error = "Servings must be a whole number.";
            return;
        }
        if name.strip() == "" {
            form_error = "Give the recipe a name.";
            return;
        }
        saving = True;
        try {
            made: RecipeSummary = await create_recipe(name.strip(), count, steps.split("\n"));
            saving = False;
            navigate("/recipe/" + made.id);
            return;
        } except RemoteError as err {
            form_error = err.detail;
        }
        saving = False;
    }

    wanted = search.strip().lower();
    shown = [r for r in items if wanted == "" or wanted in r.name.lower()];

    return <div>
        <div className="page-head">
            <div>
                <h1>Recipes</h1>
                <p
                    className="sub"
                >A recipe uses ingredients and other recipes, such as a sauce or a dough.</p>
            </div>
            <Link to="/import">
                <button type="button" className="ghost">Import a recipe with AI</button>
            </Link>
        </div>
        <div className="grid-side">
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
                <label className="field">Steps, one per line
                    <textarea
                        value={steps}
                        rows={5}
                        placeholder="Soften the onion in oil.\nAdd the tomatoes and simmer 20 minutes."
                        onInput={lambda (e: any) { steps = e.target.value; }}
                    /></label>
                <p
                    className="hint"
                    style={{"margin": "0"}}
                >You'll add what it uses on the next page.</p>
                {<div className="notice error" role="alert">{form_error}</div>
                    if form_error != ""
                    else None}
                <button type="submit" disabled={saving}>
                    {"Creating…" if saving else "Create recipe"}
                </button>
            </form>
            <section className="stack">
                <div className="row" style={{"alignItems": "center"}}>
                    <h2 style={{"margin": "0"}}>{len(items)} {"recipe"
                            if len(items) == 1
                            else "recipes"}</h2>
                    <input
                        className="grow-2"
                        placeholder="Search recipes"
                        value={search}
                        onInput={lambda (e: any) { search = e.target.value; }}
                    />
                </div>
                <ErrorNote message={load_error} onRetry={load} />
                {<Loading label="Loading your recipes…" />
                    if loading and len(items) == 0
                    else (
                        <p className="empty card">
                            {"No recipes yet. Create one, or import one with AI."
                                if len(items) == 0
                                else "No recipe matches."}
                        </p>
                            if len(shown) == 0
                            else <div className="recipe-grid">
                                {[
                                    <Link
                                        key={r.id}
                                        to={"/recipe/" + r.id}
                                        className="card recipe-card"
                                    >
                                        <strong>{r.name}</strong>
                                        <span className="meta">{r.servings} {"serving"
                                                if r.servings == 1
                                                else "servings"} · {r.uses_count} {"item"
                                                if r.uses_count == 1
                                                else "items"}</span>
                                        <span><strong>{money(r.cost_per_serving)}</strong> <span
                                                className="meta"
                                            >per serving</span></span>
                                        <AllergenChips
                                            items={r.allergens}
                                            none_label="No allergens"
                                        />
                                    </Link>
                                    for r in shown
                                ]}
                            </div>
                    )}
            </section>
        </div>
    </div>;
}
