impl page(id: str) -> JsxPage {
    has r: RecipeDetail | None = None;
    has loading: bool = True;
    has load_error: str = "";
    has ingredients: list[IngredientView] = [];
    has recipes: list[RecipeSummary] = [];
    has editing: bool = False;
    has name: str = "";
    has servings: str = "";
    has steps: str = "";
    has edit_error: str = "";
    has kind: str = "ingredient";
    has item: str = "";
    has qty: str = "";
    has use_error: str = "";
    has busy: bool = False;
    has swap_for: str = "";
    has swaps: list[Suggestion] = [];
    has swapping: bool = False;
    has swap_error: str = "";

    async def load {
        loading = True;
        load_error = "";
        try {
            r = await get_recipe(id);
            ingredients = await list_ingredients();
            recipes = await list_recipes();
        } except RemoteError as e {
            load_error = problem(e);
        }
        loading = False;
    }

    async can with [id] entry {
        r = None;
        swaps = [];
        swap_for = "";
        swap_error = "";
        editing = False;
        item = "";
        qty = "";
        use_error = "";
        await load();
    }

    def start_edit {
        if r is not None {
            name = r.name;
            servings = str(r.servings);
            steps = "\n".join(r.steps);
            edit_error = "";
            editing = True;
        }
    }

    async def save_edit(e: any) {
        e.preventDefault();
        count: int = parseInt(servings);
        if isNaN(count) or count < 1 {
            edit_error = "Servings must be a whole number, 1 or more.";
            return;
        }
        busy = True;
        try {
            r = await update_recipe(id, name, count, steps.split("\n"));
            editing = False;
            edit_error = "";
        } except RemoteError as err {
            edit_error = problem(err);
        }
        busy = False;
    }

    async def drop_recipe {
        if r is None or not window.confirm("Delete this recipe?") {
            return;
        }
        try {
            await delete_recipe(id);
            navigate("/recipes");
        } except RemoteError as err {
            load_error = problem(err);
        }
    }

    async def save_use(e: any) {
        e.preventDefault();
        amount: float = parseFloat(qty);
        if item == "" {
            use_error = "Pick an ingredient or a recipe.";
            return;
        }
        if isNaN(amount) or amount <= 0 {
            use_error = "Enter a quantity more than zero.";
            return;
        }
        busy = True;
        use_error = "";
        try {
            r = await set_use(id, kind, item, amount);
            item = "";
            qty = "";
            recipes = await list_recipes();
        } except RemoteError as err {
            use_error = problem(err);
        }
        busy = False;
    }

    async def ask_swaps {
        if swap_for == "" {
            swap_error = "Pick an allergen first.";
            return;
        }
        swapping = True;
        swap_error = "";
        swaps = [];
        try {
            swaps = await suggest_substitutes(id, swap_for);
        } except RemoteError as err {
            swap_error = problem(err);
        }
        swapping = False;
    }

    def edit_use(u: UseView) {
        kind = u.kind;
        item = u.id;
        qty = str(u.qty);
        use_error = "";
    }

    async def drop_use(u: UseView) {
        busy = True;
        try {
            r = await remove_use(id, u.kind, u.id);
            recipes = await list_recipes();
        } except RemoteError as err {
            use_error = problem(err);
        }
        busy = False;
    }

    if r is None {
        return <div className="stack-lg">
            <Link to="/recipes" className="muted">← Recipes</Link>
            {<Spinner label="Loading the recipe…" /> if loading else None}
            <ErrorBox message={load_error} onRetry={load} />
        </div>;
    }
    d: RecipeDetail = r;
    unit_word = "in its unit";
    for i in ingredients {
        if i.id == item {
            unit_word = i.unit;
        }
    }
    choices = (
        [<option key={i.id} value={i.id}>{i.name} ({i.unit})</option> for i in ingredients]
            if kind == "ingredient"
            else [
                <option key={x.id} value={x.id}>{x.name}</option>
                for x in recipes
                if x.id != d.id
            ]
    );

    return <div className="stack-lg">
        <Link to="/recipes" className="muted">← Recipes</Link>
        <ErrorBox message={load_error} onRetry={load} />
        {<form className="card stack" onSubmit={save_edit}>
            <h2>Edit recipe</h2>
            <div className="grid-2">
                <label className="field">
                    <span>Name</span>
                    <input value={name} onInput={lambda (e: any) { name = e.target.value; }} />
                </label>
                <label className="field">
                    <span>Servings it makes</span>
                    <input
                        type="number"
                        min="1"
                        step="1"
                        value={servings}
                        onInput={lambda (e: any) { servings = e.target.value; }}
                    />
                </label>
            </div>
            <label className="field">
                <span>Steps, one per line</span>
                <textarea
                    rows={8}
                    value={steps}
                    onInput={lambda (e: any) { steps = e.target.value; }}
                />
            </label>
            {<div className="alert" role="alert">{edit_error}</div> if edit_error != "" else None}
            <div className="row">
                <button className="btn primary" type="submit" disabled={busy}>Save</button>
                <button
                    className="btn ghost"
                    type="button"
                    onClick={lambda { editing = False; }}
                >Cancel</button>
            </div>
        </form>
            if editing
            else <div className="page-head">
                <div className="stack" style={{"gap": "0.35rem"}}>
                    <h1>{d.name}</h1>
                    <span className="muted">Makes {d.servings} serving{(
                            "" if d.servings == 1 else "s"
                        )}</span>
                </div>
                <div className="row no-print">
                    <button className="btn" onClick={start_edit}>Edit</button>
                    <button className="btn danger" onClick={drop_recipe}>Delete</button>
                </div>
            </div>}
        <div className="cols">
            <div className="stack-lg">
                <section className="card stack">
                    <h2>What it uses</h2>
                    {<p
                        className="empty"
                    >It uses nothing yet. Add an ingredient or a recipe below.</p>
                        if len(d.uses) == 0
                        else <div className="table-wrap">
                            <table className="table">
                                <thead>
                                    <tr>
                                        <th>Item</th>
                                        <th className="num">Quantity</th>
                                        <th className="num">Cost</th>
                                        <th></th>
                                    </tr>
                                </thead>
                                <tbody>
                                    {[
                                        <tr key={u.kind + u.id}>
                                            <td>
                                                <div className="row" style={{"gap": "0.4rem"}}>
                                                    <span className={"kind " + u.kind}>
                                                        {u.kind}
                                                    </span>
                                                    {<Link to={"/recipe/" + u.id}>{u.name}</Link>
                                                        if u.kind == "recipe"
                                                        else <span className="strong">
                                                            {u.name}
                                                        </span>}
                                                </div>
                                                <Chips names={u.allergens} />
                                            </td>
                                            <td className="num">{qty_text(u.qty)} {u.unit}</td>
                                            <td className="num">{money(u.cost)}</td>
                                            <td className="actions no-print">
                                                <button
                                                    className="btn small ghost"
                                                    onClick={lambda { edit_use(u); }}
                                                >Change</button>
                                                <button
                                                    className="btn small danger"
                                                    disabled={busy}
                                                    onClick={lambda { drop_use(u) }}
                                                >Remove</button>
                                            </td>
                                        </tr>
                                        for u in d.uses
                                    ]}
                                </tbody>
                                <tfoot>
                                    <tr>
                                        <td>Whole recipe</td>
                                        <td></td>
                                        <td className="num">{money(d.total_cost)}</td>
                                        <td></td>
                                    </tr>
                                </tfoot>
                            </table>
                        </div>}
                    <form className="stack no-print add-use" onSubmit={save_use}>
                        <h3>Add or change a use</h3>
                        <div className="row">
                            <div className="tabs" style={{"flex": "0 0 auto"}}>
                                <button
                                    type="button"
                                    className={"tab" + (" on" if kind == "ingredient" else "")}
                                    onClick={lambda {
                                        kind = "ingredient";
                                        item = "";
                                    }}
                                >Ingredient</button>
                                <button
                                    type="button"
                                    className={"tab" + (" on" if kind == "recipe" else "")}
                                    onClick={lambda {
                                        kind = "recipe";
                                        item = "";
                                    }}
                                >Recipe</button>
                            </div>
                        </div>
                        <div className="grid-3">
                            <label className="field">
                                <span>{("Ingredient" if kind == "ingredient" else "Recipe")}</span>
                                <select
                                    value={item}
                                    onChange={lambda (e: any) { item = e.target.value; }}
                                ><option value="">Choose…</option>{choices}</select>
                            </label>
                            <label className="field">
                                <span>Quantity ({(
                                        unit_word if kind == "ingredient" else "servings"
                                    )})</span>
                                <input
                                    value={qty}
                                    inputMode="decimal"
                                    placeholder={("200" if kind == "ingredient" else "1")}
                                    onInput={lambda (e: any) { qty = e.target.value; }}
                                />
                            </label>
                            <div className="field" style={{"justifyContent": "flex-end"}}>
                                <button className="btn primary" type="submit" disabled={busy}>
                                    {("Saving…" if busy else "Save use")}
                                </button>
                            </div>
                        </div>
                        {<p className="hint">Your larder is empty: <Link
                                to="/larder"
                            >add ingredients</Link> first.</p>
                            if kind == "ingredient" and len(ingredients) == 0
                            else None}
                        {<div className="alert" role="alert">{use_error}</div>
                            if use_error != ""
                            else None}
                    </form>
                </section>
                <section className="card stack">
                    <h2>Steps</h2>
                    {<p className="muted">No steps written yet.</p>
                        if len(d.steps) == 0
                        else <ol className="steps">
                            {[<li key={str(n)}>{s}</li> for (n, s) in enumerate(d.steps)]}
                        </ol>}
                </section>
            </div>
            <div className="stack-lg">
                <section className="card stack">
                    <h2>Cost</h2>
                    <div className="row spread">
                        <div className="stat">
                            <span className="stat-num">{money(d.cost_per_serving)}</span>
                            <span className="muted">per serving</span>
                        </div>
                        <div className="stat" style={{"textAlign": "right"}}>
                            <span className="strong">{money(d.total_cost)}</span>
                            <span className="muted">for all {d.servings}</span>
                        </div>
                    </div>
                </section>
                <section className="card stack">
                    <h2>Allergens</h2>
                    {<p className="muted">None of the six allergens, however deep it goes.</p>
                        if len(d.allergens) == 0
                        else <div className="sources">
                            {[
                                <div key={a} className="stack" style={{"gap": "0.25rem"}}>
                                    <Chips names={[a]} />
                                    {[
                                        <div key={s.via_kind + s.via_id} className="source">
                                            <span>from {(
                                                    <Link to={"/recipe/" + s.via_id}>
                                                        {s.via_name}
                                                    </Link>
                                                        if s.via_kind == "recipe"
                                                        else <span className="strong">
                                                            {s.via_name}
                                                        </span>
                                                )}</span>
                                            {<span className="path">{" → ".join(s.path)}</span>
                                                if len(s.path) > 1
                                                else None}
                                        </div>
                                        for s in d.sources
                                        if s.allergen == a
                                    ]}
                                </div>
                                for a in d.allergens
                            ]}
                        </div>}
                </section>
                <section className="card stack no-print">
                    <h2>✨ Substitutes</h2>
                    {<p
                        className="muted"
                    >Nothing here brings in an allergen, so there is nothing to swap.</p>
                        if len(d.allergens) == 0
                        else <div className="stack">
                            <p
                                className="muted hint"
                            >Pick an allergen and AI suggests what to use in place of the ingredients that bring it in.</p>
                            <div className="row">
                                <select
                                    style={{"flex": "1"}}
                                    value={swap_for}
                                    aria-label="Allergen"
                                    onChange={lambda (e: any) {
                                        swap_for = e.target.value;
                                        swaps = [];
                                        swap_error = "";
                                    }}
                                >
                                    <option value="">Choose an allergen…</option>
                                    {[<option key={a} value={a}>{a}</option> for a in d.allergens]}
                                </select>
                                <button
                                    className="btn primary"
                                    onClick={ask_swaps}
                                    disabled={swapping or swap_for == ""}
                                >{("Asking…" if swapping else "Ask AI")}</button>
                            </div>
                            {<Spinner label="AI is thinking of substitutes…" />
                                if swapping
                                else None}
                            <ErrorBox message={swap_error} onRetry={ask_swaps} />
                            {[
                                <div key={str(n)} className="suggestion">
                                    <div><span className="strong">{s.substitute}</span> <span
                                            className="muted"
                                        >instead of {s.ingredient}</span></div>
                                    {<span className="path">in {" → ".join(s.path)}</span>
                                        if len(s.path) > 1
                                        else None}
                                    <span>{s.reason}</span>
                                </div>
                                for (n, s) in enumerate(swaps)
                            ]}
                        </div>}
                </section>
                <section className="card stack">
                    <h2>Used in</h2>
                    {<p className="muted">No recipe uses this one.</p>
                        if len(d.used_in) == 0
                        else <ul className="list">
                            {[
                                <li key={u.id} className="list-item">
                                    <Link to={"/recipe/" + u.id}>{u.name}</Link>
                                    <span className="muted hint">
                                        {("directly" if u.direct else "through another recipe")}
                                    </span>
                                </li>
                                for u in d.used_in
                            ]}
                        </ul>}
                </section>
            </div>
        </div>
    </div>;
}
