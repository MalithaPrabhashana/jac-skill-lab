impl page -> JsxPage {
    has items: list[RecipeSummary] = [];
    has loading: bool = True;
    has error: str = "";
    has name: str = "";
    has servings: str = "4";
    has steps: str = "";
    has form_error: str = "";
    has busy: bool = False;

    async def load {
        loading = True;
        error = "";
        try {
            items = await list_recipes();
        } except RemoteError as e {
            error = problem(e);
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    async def create(e: any) {
        e.preventDefault();
        form_error = "";
        if name.strip() == "" {
            form_error = "Give the recipe a name.";
            return;
        }
        count = 0;
        try {
            count = int(servings.strip());
        } except Exception {
            form_error = "Servings must be a whole number.";
            return;
        }
        busy = True;
        try {
            made = await create_recipe(name, count, steps.split("\n"));
            busy = False;
            navigate("/recipe/" + made.id);
        } except RemoteError as err {
            form_error = problem(err);
            busy = False;
        }
    }

    return <div>
        <div className="page-head">
            <div>
                <h1>Recipes</h1>
                <p
                    className="sub"
                >Recipes can use ingredients and other recipes, such as a sauce or a dough.</p>
            </div>
            <Link to="/import" className="btn">✨ Import a recipe with AI</Link>
        </div>
        <div className="grid-side">
            <div className="card">
                <h2>Your recipes ({len(items)})</h2>
                {<Loading />
                    if loading
                    else (
                        <ErrorBox message={error} onRetry={load} />
                            if error != ""
                            else (
                                <p
                                    className="empty"
                                >No recipes yet. Create one, or import one with AI.</p>
                                    if len(items) == 0
                                    else <div className="table-wrap">
                                        <table>
                                            <thead>
                                                <tr>
                                                    <th>Recipe</th>
                                                    <th className="num">Serves</th>
                                                    <th className="num">Cost / serving</th>
                                                    <th>Allergens</th>
                                                </tr>
                                            </thead>
                                            <tbody>
                                                {[
                                                    <tr key={r.id}>
                                                        <td>
                                                            <Link to={"/recipe/" + r.id}>
                                                                <strong>{r.name}</strong>
                                                            </Link>
                                                            <div
                                                                className="muted small-text"
                                                            >{r.uses} {"item"
                                                                    if r.uses == 1
                                                                    else "items"}</div>
                                                        </td>
                                                        <td className="num">{r.servings}</td>
                                                        <td className="num">
                                                            {money(r.cost_per_serving)}
                                                        </td>
                                                        <td>
                                                            <AllergenChips
                                                                allergens={r.allergens}
                                                                none="—"
                                                            />
                                                        </td>
                                                    </tr>
                                                    for r in items
                                                ]}
                                            </tbody>
                                        </table>
                                    </div>
                            )
                    )}
            </div>
            <div className="card">
                <h2>New recipe</h2>
                <form className="stack" onSubmit={create}>
                    <label className="field">Name
                        <input
                            name="name"
                            value={name}
                            placeholder="e.g. Béchamel sauce"
                            onInput={lambda (e: any) { name = e.target.value; }}
                        /></label>
                    <label className="field">Servings
                        <input
                            name="servings"
                            inputMode="numeric"
                            value={servings}
                            onInput={lambda (e: any) { servings = e.target.value; }}
                        /></label>
                    <label className="field">Steps, one per line
                        <textarea
                            name="steps"
                            rows={5}
                            value={steps}
                            onInput={lambda (e: any) { steps = e.target.value; }}
                        /></label>
                    {<ErrorBox message={form_error} /> if form_error != "" else None}
                    <div className="row end">
                        <button className="primary" type="submit" disabled={busy}>
                            {"Creating…" if busy else "Create recipe"}
                        </button>
                    </div>
                    <p
                        className="muted small-text"
                        style={{"margin": 0}}
                    >You add what it uses on the recipe's page.</p>
                </form>
            </div>
        </div>
    </div>;
}
