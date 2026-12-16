impl page -> JsxPage {
    has items: list[RecipeSummary] = [];
    has loading: bool = True;
    has load_error: str = "";
    has name: str = "";
    has servings: str = "4";
    has form_error: str = "";
    has saving: bool = False;

    async def load {
        loading = True;
        load_error = "";
        try {
            items = await list_recipes();
        } except RemoteError as e {
            load_error = "Couldn't load your recipes: " + e.detail;
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    async def create(e: any) {
        e.preventDefault();
        form_error = "";
        count = int(servings) if servings.strip().isdigit() else 0;
        if name.strip() == "" {
            form_error = "Give the recipe a name.";
            return;
        }
        if count < 1 {
            form_error = "Servings must be a whole number of 1 or more.";
            return;
        }
        saving = True;
        try {
            made = await create_recipe(name, count, []);
            saving = False;
            navigate("/recipe/" + made);
            return;
        } except RemoteError as err {
            form_error = err.detail;
        }
        saving = False;
    }

    return <>
        <div className="page-head">
            <div>
                <h1>Recipes</h1>
                <p>A recipe can use ingredients and other recipes, such as a sauce or a dough.</p>
            </div>
            <Link className="btn" to="/import">✨ Import with AI</Link>
        </div>
        <div className="grid-2">
            <section className="card" aria-labelledby="recipes-list">
                <h2 id="recipes-list">Your recipes</h2>
                {<Loading text="Loading your recipes…" /> if loading else None}
                <ErrorBox message={load_error} onRetry={load} />
                {<p
                    className="empty"
                >No recipes yet. Start one with the form, or import one with AI.</p>
                    if not loading and load_error == "" and len(items) == 0
                    else None}
                {<div className="table-wrap">
                    <table>
                        <thead>
                            <tr>
                                <th>Recipe</th>
                                <th className="num">Serves</th>
                                <th className="num">Per serving</th>
                                <th>Allergens</th>
                            </tr>
                        </thead>
                        <tbody>
                            {[
                                <tr key={r.id}>
                                    <td>
                                        <Link to={"/recipe/" + r.id}><b>{r.name}</b></Link>
                                        {<div className="muted small">nothing added yet</div>
                                            if r.uses == 0
                                            else None}
                                    </td>
                                    <td className="num">{r.servings}</td>
                                    <td className="num">{money(r.cost_per_serving)}</td>
                                    <td>
                                        <div className="chips">
                                            {[
                                                <span key={a} className="tag">{a}</span>
                                                for a in r.allergens
                                            ]}
                                            {<span className="muted small">none</span>
                                                if len(r.allergens) == 0
                                                else None}
                                        </div>
                                    </td>
                                </tr>
                                for r in items
                            ]}
                        </tbody>
                    </table>
                </div>
                    if len(items) > 0
                    else None}
            </section>
            <section className="card" aria-labelledby="recipes-new">
                <h2 id="recipes-new">New recipe</h2>
                <form onSubmit={create}>
                    <div className="field">
                        <label htmlFor="rec-name">Name</label>
                        <input
                            id="rec-name"
                            value={name}
                            placeholder="e.g. Pizza dough"
                            onInput={lambda (e: any) { name = e.target.value; }}
                        />
                    </div>
                    <div className="field">
                        <label htmlFor="rec-serves">Servings it makes</label>
                        <input
                            id="rec-serves"
                            type="number"
                            min="1"
                            step="1"
                            value={servings}
                            onInput={lambda (e: any) { servings = e.target.value; }}
                        />
                    </div>
                    <ErrorBox message={form_error} />
                    <button className="btn primary" type="submit" disabled={saving}>
                        {"Creating…" if saving else "Create recipe"}
                    </button>
                    <p className="muted small">You'll add ingredients, recipes and steps next.</p>
                </form>
            </section>
        </div>
    </>;
}
