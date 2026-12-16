impl page -> JsxPage {
    has rows: list[RecipeRow] = [];
    has loaded: bool = False;
    has problem: str = "";
    has name: str = "";
    has servings: str = "4";
    has busy: bool = False;
    has filter: str = "";

    async def load {
        try {
            got: list[RecipeRow] = await recipes();
            rows = got;
            problem = "";
        } except RemoteError as err {
            problem = "Couldn't load your recipes: " + err.detail;
        }
        loaded = True;
    }

    async can with entry {
        await load();
    }

    async def create(e: any) {
        e.preventDefault();
        count = int(servings) if servings.strip() != "" else 0;
        busy = True;
        try {
            out: Outcome = await save_recipe("", name, count, []);
            if out.ok {
                navigate("/recipe/" + out.id);
            } else {
                problem = out.message;
            }
        } except RemoteError as err {
            problem = "Couldn't create the recipe: " + err.detail;
        }
        busy = False;
    }

    shown = [r for r in rows if filter.strip() == "" or filter.strip().lower() in r.name.lower()];

    return <>
        <div className="page-head">
            <div>
                <h1>Recipes</h1>
                <p
                    className="sub"
                >A recipe can use ingredients and other recipes, such as a sauce or a dough.</p>
            </div>
            <Link to="/paste" className="button">Paste a recipe with AI</Link>
        </div>
        <Notice text={problem} kind="error" />
        <form className="card" onSubmit={create}>
            <h2>New recipe</h2>
            <div className="row">
                <label className="field">Name
                    <input
                        value={name}
                        placeholder="Margherita pizza"
                        onInput={lambda (e: any) { name = e.target.value; }}
                    /></label>
                <label className="field narrow">Servings
                    <input
                        type="number"
                        min="1"
                        step="1"
                        value={servings}
                        onInput={lambda (e: any) { servings = e.target.value; }}
                    /></label>
                <div className="narrow">
                    <button type="submit" disabled={busy}>
                        {"Creating…" if busy else "Create recipe"}
                    </button>
                </div>
            </div>
        </form>
        <div className="card">
            <div className="row" style={{"marginBottom": "0.5rem"}}>
                <h2 style={{"margin": "0"}}>{f"{len(rows)} recipes"}</h2>
                <input
                    placeholder="Search"
                    value={filter}
                    onInput={lambda (e: any) { filter = e.target.value; }}
                />
            </div>
            {<Loading />
                if not loaded
                else (
                    <p className="empty">No recipes yet. Create one above, or paste one in.</p>
                        if len(shown) == 0
                        else <div className="table-wrap">
                            <table>
                                <thead>
                                    <tr>
                                        <th>Recipe</th>
                                        <th className="num">Servings</th>
                                        <th className="num">Cost / serving</th>
                                        <th>Allergens</th>
                                        <th className="num">Used in</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    {[
                                        <tr key={r.id}>
                                            <td>
                                                <Link to={"/recipe/" + r.id}>
                                                    <strong>{r.name}</strong>
                                                </Link>
                                                <div className="muted">{f"{r.uses} items"}</div>
                                            </td>
                                            <td className="num">{r.servings}</td>
                                            <td className="num">{money(r.cost_per_serving)}</td>
                                            <td><Chips items={r.allergens} empty="none" /></td>
                                            <td className="num">
                                                {r.used_in if r.used_in > 0 else "—"}
                                            </td>
                                        </tr>
                                        for r in shown
                                    ]}
                                </tbody>
                            </table>
                        </div>
                )}
        </div>
    </>;
}
