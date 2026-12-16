impl page -> JsxPage {
    has items: list[RecipeInfo] = [];
    has loading: bool = True;
    has failure: str = "";
    has name: str = "";
    has servings: str = "4";
    has steps: str = "";
    has saving: bool = False;
    has note: str = "";
    has query: str = "";

    async def load {
        loading = True;
        failure = "";
        try {
            items = await list_recipes();
        } except RemoteError as err {
            failure = "Couldn't load your recipes: " + str(err.detail);
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    async def create(e: any) {
        e.preventDefault();
        count = 0;
        try {
            count = int(servings.strip());
        } except ValueError {
            note = "Servings must be a whole number.";
            return;
        }
        saving = True;
        note = "";
        try {
            res: Outcome = await create_recipe(name, count, steps.split("\n"));
            if res.ok {
                navigate("/recipe/" + res.id);
            } else {
                note = res.message;
            }
        } except RemoteError as err {
            note = "Couldn't create it: " + str(err.detail);
        }
        saving = False;
    }

    needle = query.strip().lower();
    shown = [r for r in items if needle == "" or needle in r.name.lower()];

    return <section className="page">
        <div className="page-head">
            <div>
                <h1>Recipes</h1>
                <p
                    className="muted"
                >Dishes, sauces and doughs. A recipe can use other recipes, as deep as you like.</p>
            </div>
            <Link to="/paste" className="btn">✦ Import with AI</Link>
        </div>
        <div className="grid two">
            <form className="card stack" onSubmit={create} aria-label="New recipe">
                <h2>New recipe</h2>
                <label className="field">
                    <span>Name</span>
                    <input
                        value={name}
                        placeholder="e.g. Tomato sauce"
                        onInput={lambda (e: any) { name = e.target.value; }}
                    />
                </label>
                <label className="field">
                    <span>Servings it makes</span>
                    <input
                        inputMode="numeric"
                        value={servings}
                        onInput={lambda (e: any) { servings = e.target.value; }}
                    />
                </label>
                <label className="field">
                    <span>Steps <em className="muted">(one per line)</em></span>
                    <textarea
                        rows={6}
                        value={steps}
                        placeholder="Soften the onion in oil.\nAdd the tomatoes and simmer 20 minutes."
                        onInput={lambda (e: any) { steps = e.target.value; }}
                    ></textarea>
                </label>
                <Notice message={note} ok={False} />
                <button type="submit" className="btn primary" disabled={saving}>
                    {"Creating…" if saving else "Create recipe"}
                </button>
                <p
                    className="muted small"
                >You add ingredients and other recipes on the recipe's page.</p>
            </form>
            <div className="card">
                <div className="card-head">
                    <h2>Your recipes <span className="count">{len(items)}</span></h2>
                    <input
                        className="search"
                        type="search"
                        placeholder="Filter"
                        aria-label="Filter recipes"
                        value={query}
                        onInput={lambda (e: any) { query = e.target.value; }}
                    />
                </div>
                {<Spinner label="Loading your recipes…" />
                    if loading
                    else (
                        <ErrorNote message={failure} onRetry={load} />
                            if failure != ""
                            else (
                                <p className="empty">
                                    {"No recipes yet. Create one, or import one with AI."
                                        if len(items) == 0
                                        else "No recipe matches."}
                                </p>
                                    if len(shown) == 0
                                    else <ul className="list">
                                        {[
                                            <li key={r.id}>
                                                <Link
                                                    to={"/recipe/" + r.id}
                                                    className="recipe-link"
                                                >
                                                    <span className="strong">{r.name}</span>
                                                    <span className="meta">
                                                        <span>{money(
                                                                r.cost_per_serving
                                                            )} / serving</span>
                                                        <span>{r.servings} {"serving"
                                                                if r.servings == 1
                                                                else "servings"}</span>
                                                        <span>{r.uses} {"use"
                                                                if r.uses == 1
                                                                else "uses"}</span>
                                                        <AllergenChips
                                                            items={r.allergens}
                                                            empty="no allergens"
                                                        />
                                                    </span>
                                                </Link>
                                            </li>
                                            for r in shown
                                        ]}
                                    </ul>
                            )
                    )}
            </div>
        </div>
    </section>;
}
