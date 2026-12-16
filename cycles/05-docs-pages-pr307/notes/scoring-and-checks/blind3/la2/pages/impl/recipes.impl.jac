impl page -> JsxPage {
    has items: list[RecipeSummary] = [];
    has loading: bool = True;
    has load_error: str = "";
    has name: str = "";
    has servings: str = "4";
    has steps: str = "";
    has saving: bool = False;
    has problem: str = "";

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
        count = int(servings) if servings.strip().isdigit() else 0;
        if count < 1 {
            problem = "Servings must be a whole number, 1 or more.";
            return;
        }
        saving = True;
        problem = "";
        try {
            done = await save_recipe("", name, count, steps.split("\n"));
            if done.ok {
                navigate(f"/recipe/{done.id}");
            } else {
                problem = done.error;
            }
        } except RemoteError as err {
            problem = f"Couldn't save: {err.detail}";
        }
        saving = False;
    }

    return <div>
        <div className="page-head">
            <div><h1>Recipes</h1><p>Dishes, and the sauces and doughs that go into them.</p></div>
            <Link to="/paste" className="button">Paste a recipe with AI</Link>
        </div>
        <div className="grid">
            <section className="card" aria-labelledby="recipe-list">
                <h2 id="recipe-list">Your recipes</h2>
                <Notice text={load_error} onRetry={load} />
                {<Spinner label="Loading recipes…" /> if loading and len(items) == 0 else None}
                {<p className="empty">No recipes yet. Start one with the form, or paste one in.</p>
                    if not loading and len(items) == 0 and load_error == ""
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
                                        <Link to={f"/recipe/{r.id}"}><b>{r.name}</b></Link>
                                        {<div className="small muted">nothing added yet</div>
                                            if r.uses == 0
                                            else None}
                                    </td>
                                    <td className="num">{r.servings}</td>
                                    <td className="num">{money(r.cost_per_serving)}</td>
                                    <td><AllergenTags items={r.allergens} /></td>
                                </tr>
                                for r in items
                            ]}
                        </tbody>
                    </table>
                </div>
                    if len(items) > 0
                    else None}
            </section>
            <section className="card" aria-labelledby="recipe-form">
                <h2 id="recipe-form">New recipe</h2>
                <form className="stack" onSubmit={create}>
                    <label className="field">Name
                        <input
                            value={name}
                            placeholder="Pizza dough"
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
                            placeholder="Mix the flour and water.\nKnead for 10 minutes."
                            onInput={lambda (e: any) { steps = e.target.value; }}
                        /></label>
                    {<div className="notice error" role="alert">{problem}</div>
                        if problem != ""
                        else None}
                    <button className="primary" type="submit" disabled={saving}>
                        {"Creating…" if saving else "Create recipe"}
                    </button>
                    <p
                        className="small muted"
                    >You'll add its ingredients and recipes on the next page.</p>
                </form>
            </section>
        </div>
    </div>;
}
