impl page -> JsxPage {
    has items: list[RecipeSummary] = [];
    has loading: bool = True;
    has problem: str = "";
    has name: str = "";
    has servings: str = "4";
    has steps: str = "";
    has saving: bool = False;
    has form_error: str = "";
    has query: str = "";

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
        form_error = "";
        count = parseInt(servings);
        if isNaN(count) or count < 1 {
            form_error = "Servings must be a whole number of 1 or more.";
            return;
        }
        saving = True;
        try {
            out: Outcome = await create_recipe(name, int(count), steps.split("\n"));
            if out.ok {
                navigate("/recipe/" + out.id);
            } else {
                form_error = out.error;
            }
        } except RemoteError as err {
            form_error = "Couldn't save: " + err.detail;
        }
        saving = False;
    }

    shown = [r for r in items if query.strip().lower() in r.name.lower()];

    return <section className="page">
        <div className="page-head">
            <div>
                <h1>Recipes</h1>
                <p
                    className="muted"
                >What each dish costs per serving and which allergens it holds, however deep they hide.</p>
            </div>
            <Link to="/import" className="button-link">Paste a recipe with AI</Link>
        </div>
        <div className="split">
            <form className="card stack" onSubmit={create}>
                <h2>New recipe</h2>
                <label className="field">
                    <span>Name</span>
                    <input
                        name="recipe-name"
                        value={name}
                        placeholder="Tomato sauce"
                        onInput={lambda (e: any) { name = e.target.value; }}
                    />
                </label>
                <label className="field">
                    <span>Servings it makes</span>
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
                        value={steps}
                        placeholder="Soften the onion.\nAdd the tomatoes and simmer."
                        onInput={lambda (e: any) { steps = e.target.value; }}
                    ></textarea>
                </label>
                {<p className="error" role="alert">{form_error}</p> if form_error != "" else None}
                <div className="row end">
                    <button type="submit" className="primary" disabled={saving}>
                        {"Saving…" if saving else "Create recipe"}
                    </button>
                </div>
                <p
                    className="muted small"
                >You add ingredients and other recipes on the recipe's page.</p>
            </form>
            <div className="card">
                <div className="row between">
                    <h2>{len(items)} recipe{"" if len(items) == 1 else "s"}</h2>
                    <input
                        className="search"
                        placeholder="Search"
                        value={query}
                        onInput={lambda (e: any) { query = e.target.value; }}
                    />
                </div>
                <Problem text={problem} retry={load} />
                {<Spinner label="Loading your recipes…" /> if loading else None}
                {<p
                    className="empty"
                >No recipes yet. Create one, or paste one on the Import page.</p>
                    if not loading and len(items) == 0 and problem == ""
                    else None}
                <ul className="list">
                    {[
                        <li key={r.id} className="list-row">
                            <div className="grow">
                                <Link to={"/recipe/" + r.id} className="title-link">{r.name}</Link>
                                <div className="muted small">{r.servings} serving{""
                                        if r.servings == 1
                                        else "s"} · {r.uses} item{""
                                        if r.uses == 1
                                        else "s"} · {money(r.cost_per_serving)} per serving
                                </div>
                            </div>
                            <Chips items={r.allergens} empty="No allergens" />
                        </li>
                        for r in shown
                    ]}
                </ul>
            </div>
        </div>
    </section>;
}
