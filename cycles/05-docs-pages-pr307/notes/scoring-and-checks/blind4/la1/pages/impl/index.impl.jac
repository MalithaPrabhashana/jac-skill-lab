impl page -> JsxPage {
    has items: list[RecipeSummary] = [];
    has loading: bool = True;
    has problem: str = "";
    has name: str = "";
    has servings: str = "4";
    has steps: str = "";
    has saving: bool = False;
    has formProblem: str = "";
    has filter: str = "";

    async def load {
        loading = True;
        problem = "";
        try {
            items = await list_recipes();
        } except RemoteError as err {
            problem = f"Couldn't load your recipes: {err.detail}";
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    async def create(e: any) {
        e.preventDefault();
        formProblem = "";
        count = 0;
        try {
            count = int(servings.strip());
        } except ValueError {
            formProblem = "Servings must be a whole number.";
            return;
        }
        saving = True;
        try {
            done: Outcome = await save_recipe("", name, count, steps.split("\n"));
            if done.ok {
                navigate("/recipe/" + done.id);
            } else {
                formProblem = done.error;
            }
        } except RemoteError as err {
            formProblem = f"Couldn't save: {err.detail}";
        }
        saving = False;
    }

    shown = [r for r in items if filter.strip().lower() in r.name.lower()];
    return <section className="page">
        <div className="head-row">
            <div className="page-head">
                <h1>Recipes</h1>
                <p
                    className="muted"
                >Recipes can use ingredients and other recipes, like a sauce or a dough.</p>
            </div>
            <Link to="/import" className="btn">Import a recipe with AI</Link>
        </div>
        <div className="split">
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
                        value={servings}
                        inputMode="numeric"
                        onInput={lambda (e: any) { servings = e.target.value; }}
                    />
                </label>
                <label className="field">
                    <span>Steps, one per line</span>
                    <textarea
                        value={steps}
                        rows={5}
                        placeholder="Soften the onion in oil.\nAdd the tomatoes and simmer 20 minutes."
                        onInput={lambda (e: any) { steps = e.target.value; }}
                    />
                </label>
                <p className="hint">You add what it uses on the next page.</p>
                <Problem message={formProblem} />
                <div className="actions">
                    <button className="btn primary" type="submit" disabled={saving}>
                        {"Creating…" if saving else "Create recipe"}
                    </button>
                </div>
            </form>
            <div className="stack">
                <div className="list-head">
                    <h2>{len(items)} recipe{"" if len(items) == 1 else "s"}</h2>
                    <input
                        className="search"
                        placeholder="Filter"
                        aria-label="Filter recipes"
                        value={filter}
                        onInput={lambda (e: any) { filter = e.target.value; }}
                    />
                </div>
                <Problem message={problem} onRetry={load} />
                {<Loading />
                    if loading
                    else (
                        <p
                            className="empty card"
                        >No recipes yet. Create one, or import one with AI.</p>
                            if len(items) == 0
                            else <div className="grid-cards">
                                {[
                                    <Link
                                        key={r.id}
                                        to={"/recipe/" + r.id}
                                        className="card recipe-card"
                                    >
                                        <h3>{r.name}</h3>
                                        <div className="stat-line">
                                            <span>{money(r.cost_per_serving)} / serving</span>
                                            <span>{r.servings} serving{""
                                                    if r.servings == 1
                                                    else "s"}</span>
                                            <span>{r.uses} item{"" if r.uses == 1 else "s"}</span>
                                        </div>
                                        <Chips items={r.allergens} />
                                    </Link>
                                    for r in shown
                                ]}
                            </div>
                    )}
            </div>
        </div>
    </section>;
}
