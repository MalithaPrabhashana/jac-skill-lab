impl page -> JsxPage {
    has items: list[RecipeSummary] = [];
    has loading: bool = True;
    has load_error: str = "";
    has name: str = "";
    has servings: str = "4";
    has steps: str = "";
    has saving: bool = False;
    has form_error: str = "";
    has filter_text: str = "";

    async def load {
        loading = True;
        load_error = "";
        try {
            items = await list_recipes();
        } except RemoteError as err {
            load_error = "Couldn't load your recipes: " + str(err.detail);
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
        saving = True;
        try {
            res: Outcome = await create_recipe(name, count, steps.split("\n"));
            if res.ok {
                navigate("/recipe/" + res.id);
            } else {
                form_error = res.error;
            }
        } except RemoteError as err {
            form_error = "Couldn't save: " + str(err.detail);
        }
        saving = False;
    }

    shown = [r for r in items if filter_text.strip().lower() in r.name.lower()];

    return <section className="page">
        <div className="page-head">
            <div>
                <h1>Recipes</h1>
                <p
                    className="muted"
                >A recipe can use ingredients and other recipes, such as a sauce or a dough.</p>
            </div>
            <Link to="/import" className="btn btn-ghost">✨ Import with AI</Link>
        </div>
        <div className="grid-2">
            <form className="card stack" onSubmit={create}>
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
                    <span>Servings</span>
                    <input
                        name="servings"
                        type="number"
                        min="1"
                        value={servings}
                        onInput={lambda (e: any) { servings = e.target.value; }}
                    />
                </label>
                <label className="field">
                    <span>Steps, one per line</span>
                    <textarea
                        name="steps"
                        rows={5}
                        value={steps}
                        placeholder="Soften the onion in oil.\nAdd the tomatoes and simmer 20 minutes."
                        onInput={lambda (e: any) { steps = e.target.value; }}
                    />
                </label>
                <p className="hint">You add what the recipe uses on its page, after it is made.</p>
                {<div className="alert alert-error" role="alert">{form_error}</div>
                    if form_error != ""
                    else None}
                <button className="btn btn-primary" type="submit" disabled={saving}>
                    {"Saving…" if saving else "Create recipe"}
                </button>
            </form>
            <div>
                <div className="card-head">
                    <h2>Your recipes <span className="count">{len(items)}</span></h2>
                    <input
                        className="search"
                        placeholder="Filter…"
                        value={filter_text}
                        onInput={lambda (e: any) { filter_text = e.target.value; }}
                    />
                </div>
                {<ErrorBox message={load_error} retry={load} /> if load_error != "" else None}
                {<Spinner />
                    if loading and len(items) == 0
                    else (
                        <div className="card">
                            <Empty title="No recipes yet.">
                                <p
                                    className="muted"
                                >Create one here, or paste one into Import and let AI read it.</p>
                            </Empty>
                        </div>
                            if len(items) == 0 and load_error == ""
                            else <div className="recipe-grid">
                                {[
                                    <Link
                                        key={r.id}
                                        to={"/recipe/" + r.id}
                                        className="card recipe-card"
                                    >
                                        <h3>{r.name}</h3>
                                        <div className="meta">
                                            <span>{money(r.cost_per_serving)} / serving</span>
                                            <span>{r.servings} servings</span>
                                            <span>{r.uses} {"item"
                                                    if r.uses == 1
                                                    else "items"}</span>
                                        </div>
                                        <Chips items={r.allergens} />
                                        {<span className="small muted">Used in {r.used_in} {"recipe"
                                                if r.used_in == 1
                                                else "recipes"}</span>
                                            if r.used_in > 0
                                            else None}
                                    </Link>
                                    for r in shown
                                ]}
                            </div>
                    )}
            </div>
        </div>
    </section>;
}
