impl page -> JsxPage {
    has items: list[RecipeSummary] = [];
    has loading: bool = True;
    has load_error: str = "";
    has name: str = "";
    has servings: str = "4";
    has saving: bool = False;
    has problem: str = "";
    has query: str = "";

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
        count = parseInt(servings);
        if name.strip() == "" {
            problem = "Give the recipe a name.";
            return;
        }
        if isNaN(count) or count < 1 {
            problem = "Servings must be a whole number of at least 1.";
            return;
        }
        saving = True;
        problem = "";
        try {
            out = await create_recipe(name, count, []);
            if out.ok {
                navigate("/recipe/" + out.id);
            } else {
                problem = out.error;
            }
        } except RemoteError as err {
            problem = f"Couldn't create it: {err.detail}";
        }
        saving = False;
    }

    needle = query.strip().lower();
    shown = [r for r in items if needle == "" or needle in r.name.lower()];

    return <>
        <div className="page-head">
            <div>
                <h1>Recipes</h1>
                <p
                >Dishes, sauces and doughs. A recipe can use other recipes, as deep as you like.</p>
            </div>
            <Link to="/paste" className="button ghost">Import a recipe with AI</Link>
        </div>
        <div className="grid-side">
            <form className="card stack" onSubmit={create} aria-label="New recipe">
                <h2>New recipe</h2>
                <label className="field">Name
                    <input
                        value={name}
                        placeholder="Lasagne"
                        onInput={lambda (e: any) { name = e.target.value; }}
                    /></label>
                <label className="field">Servings it makes
                    <input
                        type="number"
                        min="1"
                        step="1"
                        value={servings}
                        onInput={lambda (e: any) { servings = e.target.value; }}
                    /></label>
                {<div className="notice error" role="alert">{problem}</div>
                    if problem != ""
                    else None}
                <button type="submit" disabled={saving}>
                    {"Creating…" if saving else "Create recipe"}
                </button>
                <p
                    className="hint"
                >You'll add ingredients, other recipes and steps on the next page.</p>
            </form>
            <section className="card stack">
                <div className="spread">
                    <h2>Your recipes <span className="muted small-text">({len(items)})</span></h2>
                    <input
                        style={{"maxWidth": "220px"}}
                        type="search"
                        placeholder="Search"
                        aria-label="Search recipes"
                        value={query}
                        onInput={lambda (e: any) { query = e.target.value; }}
                    />
                </div>
                <ErrorNote message={load_error} onRetry={load} />
                {<Loading label="Loading recipes…" /> if loading and len(items) == 0 else None}
                {<p className="empty">No recipes yet. Create one, or paste one in with AI.</p>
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
                                        <Link to={"/recipe/" + r.id}>
                                            <strong>{r.name}</strong>
                                        </Link>
                                        {<span
                                            className="muted small-text"
                                        > · nothing added yet</span>
                                            if r.uses == 0
                                            else None}
                                    </td>
                                    <td className="num">{r.servings}</td>
                                    <td className="num">{money(r.cost_per_serving)}</td>
                                    <td><AllergenChips items={r.allergens} none_label="none" /></td>
                                </tr>
                                for r in shown
                            ]}
                        </tbody>
                    </table>
                </div>
                    if len(items) > 0
                    else None}
            </section>
        </div>
    </>;
}
