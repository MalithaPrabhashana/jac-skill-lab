impl page(id: str) -> JsxPage {
    has detail: RecipeDetail | None = None;
    has loading: bool = True;
    has load_error: str = "";
    has missing: bool = False;
    has ingredients: list[IngredientView] = [];
    has recipes: list[Choice] = [];
    has kind: str = "ingredient";
    has target: str = "";
    has amount: str = "";
    has use_error: str = "";
    has use_loop: list[str] = [];
    has adding: bool = False;
    has editing: bool = False;
    has ed_name: str = "";
    has ed_servings: str = "";
    has ed_steps: str = "";
    has ed_error: str = "";
    has saving: bool = False;
    has notice: str = "";
    has sub_allergen: str = "";
    has sub_loading: bool = False;
    has sub_error: str = "";
    has sub_items: list[Substitute] = [];
    has sub_for: str = "";

    async def load {
        loading = True;
        load_error = "";
        try {
            got = await get_recipe(id);
            detail = got;
            missing = got is None;
            ingredients = await list_ingredients();
            recipes = await recipe_choices();
        } except RemoteError as err {
            load_error = "Couldn't load this recipe: " + str(err.detail);
        }
        loading = False;
    }

    async can with [id] entry {
        editing = False;
        notice = "";
        use_error = "";
        use_loop = [];
        sub_allergen = "";
        sub_error = "";
        sub_items = [];
        sub_for = "";
        await load();
    }

    async def ask_ai {
        sub_error = "";
        chosen = sub_allergen;
        if chosen == "" and detail is not None and len(detail.allergens) > 0 {
            chosen = detail.allergens[0].allergen;
            sub_allergen = chosen;
        }
        if chosen == "" {
            sub_error = "Pick an allergen first.";
            return;
        }
        sub_loading = True;
        sub_items = [];
        try {
            res: SubstituteResult = await suggest_substitutes(id, chosen);
            if res.ok {
                sub_items = res.items;
                sub_for = res.allergen;
            } else {
                sub_error = res.error;
            }
        } except RemoteError as err {
            sub_error = "Couldn't reach Larder to ask the AI: " + str(err.detail);
        }
        sub_loading = False;
    }

    def start_edit {
        if detail is not None {
            ed_name = detail.name;
            ed_servings = str(detail.servings);
            ed_steps = "\n".join(detail.steps);
            ed_error = "";
            editing = True;
        }
    }

    async def save_edit(e: any) {
        e.preventDefault();
        ed_error = "";
        count = 0;
        try {
            count = int(ed_servings.strip());
        } except Exception {
            ed_error = "Servings must be a whole number.";
            return;
        }
        saving = True;
        try {
            res: Outcome = await update_recipe(id, ed_name, count, ed_steps.split("\n"));
            if res.ok {
                editing = False;
                notice = "Saved.";
                await load();
            } else {
                ed_error = res.error;
            }
        } except RemoteError as err {
            ed_error = "Couldn't save: " + str(err.detail);
        }
        saving = False;
    }

    async def drop {
        if detail is None or not window.confirm("Delete the recipe " + detail.name + "?") {
            return;
        }
        try {
            res: Outcome = await delete_recipe(id);
            if res.ok {
                navigate("/recipes");
            } else {
                load_error = res.error;
            }
        } except RemoteError as err {
            load_error = "Couldn't delete it: " + str(err.detail);
        }
    }

    async def add(e: any) {
        e.preventDefault();
        use_error = "";
        use_loop = [];
        notice = "";
        if target == "" {
            use_error = "Pick " + ("an ingredient." if kind == "ingredient" else "a recipe.");
            return;
        }
        value = 0.0;
        try {
            value = float(amount.strip());
        } except Exception {
            use_error = "Enter the quantity as a number.";
            return;
        }
        adding = True;
        try {
            res: Outcome = await add_use(id, kind, target, value);
            if res.ok {
                amount = "";
                target = "";
                await load();
            } else {
                use_error = res.error;
                use_loop = res.loop;
            }
        } except RemoteError as err {
            use_error = "Couldn't add it: " + str(err.detail);
        }
        adding = False;
    }

    async def take_out(u: UseView) {
        try {
            res: Outcome = await remove_use(id, u.kind, u.id);
            if res.ok {
                await load();
            } else {
                use_error = res.error;
            }
        } except RemoteError as err {
            use_error = "Couldn't remove it: " + str(err.detail);
        }
    }

    def unit_of_target -> str {
        if kind == "recipe" {
            return "servings";
        }
        for i in ingredients {
            if i.id == target {
                return i.unit;
            }
        }
        return "";
    }

    if loading and detail is None {
        return <section className="page"><Spinner /></section>;
    }
    if load_error != "" and detail is None {
        return <section className="page"><ErrorBox message={load_error} retry={load} /></section>;
    }
    if missing or detail is None {
        return <section className="page">
            <div className="card">
                <Empty title="This recipe isn't in your collection.">
                    <Link to="/recipes">Back to recipes</Link>
                </Empty>
            </div>
        </section>;
    }
    d: RecipeDetail = detail;
    return <section className="page">
        <p className="small"><Link to="/recipes">← Recipes</Link></p>
        <div className="page-head">
            <div>
                <h1>{d.name}</h1>
                <div className="meta">
                    <span>Makes {d.servings} {"serving" if d.servings == 1 else "servings"}</span>
                    <span>{len(d.uses)} {"item" if len(d.uses) == 1 else "items"} used</span>
                </div>
            </div>
            <div className="row-actions">
                <button className="btn btn-ghost" onClick={lambda { start_edit(); }}>Edit</button>
                <button className="btn btn-danger-ghost" onClick={drop}>Delete</button>
            </div>
        </div>
        {<ErrorBox message={load_error} retry={load} /> if load_error != "" else None}
        {<div className="alert alert-ok">{notice}</div> if notice != "" else None}
        {<form className="card stack" onSubmit={save_edit}>
            <h2>Edit recipe</h2>
            <div className="row">
                <label className="field">
                    <span>Name</span>
                    <input
                        name="ed_name"
                        value={ed_name}
                        onInput={lambda (e: any) { ed_name = e.target.value; }}
                    />
                </label>
                <label className="field">
                    <span>Servings</span>
                    <input
                        name="ed_servings"
                        type="number"
                        min="1"
                        value={ed_servings}
                        onInput={lambda (e: any) { ed_servings = e.target.value; }}
                    />
                </label>
            </div>
            <label className="field">
                <span>Steps, one per line</span>
                <textarea
                    name="ed_steps"
                    rows={6}
                    value={ed_steps}
                    onInput={lambda (e: any) { ed_steps = e.target.value; }}
                />
            </label>
            {<div className="alert alert-error" role="alert">{ed_error}</div>
                if ed_error != ""
                else None}
            <div className="row-actions">
                <button className="btn btn-primary" type="submit" disabled={saving}>
                    {"Saving…" if saving else "Save"}
                </button>
                <button
                    className="btn btn-ghost"
                    type="button"
                    onClick={lambda { editing = False; }}
                >Cancel</button>
            </div>
        </form>
            if editing
            else None}
        <div className="kv card">
            <div className="kv-item">
                <div className="kv-label">Cost per serving</div>
                <div className="kv-value" data-testid="cost-per-serving">
                    {money(d.cost_per_serving)}
                </div>
            </div>
            <div className="kv-item">
                <div className="kv-label">Whole recipe</div>
                <div className="kv-value">{money(d.total_cost)}</div>
            </div>
            <div className="kv-item">
                <div className="kv-label">Allergens</div>
                <div className="kv-value"><Chips items={[a.allergen for a in d.allergens]} /></div>
            </div>
        </div>
        <div className="grid-even" style={{"marginTop": "1rem"}}>
            <div className="card">
                <h2>What it uses</h2>
                {<Empty title="Nothing yet.">
                    <p className="muted small">Add ingredients and other recipes below.</p>
                </Empty>
                    if len(d.uses) == 0
                    else <div className="table-wrap">
                        <table className="table">
                            <thead>
                                <tr>
                                    <th>Item</th>
                                    <th className="num">Quantity</th>
                                    <th className="num">Cost</th>
                                    <th />
                                </tr>
                            </thead>
                            <tbody>
                                {[
                                    <tr key={u.kind + u.id}>
                                        <td>
                                            <span className={"kind kind-" + u.kind}>{u.kind}</span>
                                            {<Link to={"/recipe/" + u.id}>{u.name}</Link>
                                                if u.kind == "recipe"
                                                else <span className="strong">{u.name}</span>}
                                            {<div><Chips items={u.allergens} /></div>
                                                if len(u.allergens) > 0
                                                else None}
                                        </td>
                                        <td className="num nowrap">{qty(u.qty)} {u.unit}</td>
                                        <td className="num nowrap">{money(u.cost)}</td>
                                        <td className="actions">
                                            <button
                                                className="btn btn-sm btn-danger-ghost"
                                                aria-label={"Remove " + u.name}
                                                onClick={lambda { take_out(u) }}
                                            >Remove</button>
                                        </td>
                                    </tr>
                                    for u in d.uses
                                ]}
                            </tbody>
                            <tfoot>
                                <tr>
                                    <td>Total</td>
                                    <td />
                                    <td className="num">{money(d.total_cost)}</td>
                                    <td />
                                </tr>
                            </tfoot>
                        </table>
                    </div>}
                <form className="stack add-use" onSubmit={add} style={{"marginTop": "1rem"}}>
                    <h3>Add to this recipe</h3>
                    <div className="row">
                        <label className="field">
                            <span>Kind</span>
                            <select
                                name="kind"
                                value={kind}
                                onChange={lambda (e: any) {
                                    kind = e.target.value;
                                    target = "";
                                }}
                            >
                                <option value="ingredient">Ingredient</option>
                                <option value="recipe">Recipe</option>
                            </select>
                        </label>
                        <label className="field">
                            <span>{"Ingredient" if kind == "ingredient" else "Recipe"}</span>
                            <select
                                name="target"
                                value={target}
                                onChange={lambda (e: any) { target = e.target.value; }}
                            >
                                <option value="">Choose…</option>
                                {[
                                    <option key={i.id} value={i.id}>{i.name} ({i.unit})</option>
                                    for i in ingredients
                                ]
                                    if kind == "ingredient"
                                    else [
                                        <option key={r.id} value={r.id}>{r.name}</option>
                                        for r in recipes
                                    ]}
                            </select>
                        </label>
                        <label className="field">
                            <span>Quantity{(" (" + unit_of_target() + ")")
                                    if unit_of_target() != ""
                                    else ""}</span>
                            <input
                                name="amount"
                                inputMode="decimal"
                                value={amount}
                                placeholder="100"
                                onInput={lambda (e: any) { amount = e.target.value; }}
                            />
                        </label>
                    </div>
                    {<div className="alert alert-error" role="alert">
                        <div>
                            <div>{use_error}</div>
                            {<div className="chips" style={{"marginTop": "0.4rem"}}>
                                {[
                                    <span key={str(n)} className="chip chip-info">{step}</span>
                                    for (n, step) in enumerate(use_loop)
                                ]}
                            </div>
                                if len(use_loop) > 0
                                else None}
                        </div>
                    </div>
                        if use_error != ""
                        else None}
                    {<p className="hint">Your larder is empty: <Link
                            to="/larder"
                        >add ingredients</Link> first.</p>
                        if kind == "ingredient" and len(ingredients) == 0
                        else None}
                    <div>
                        <button className="btn btn-primary" type="submit" disabled={adding}>
                            {"Adding…" if adding else "Add"}
                        </button>
                    </div>
                </form>
            </div>
            <div>
                <div className="card">
                    <h2>Allergens</h2>
                    {<p className="muted">No allergens, however deep it goes.</p>
                        if len(d.allergens) == 0
                        else <div>
                            {[
                                <div key={a.allergen} className="allergen-block">
                                    <h3><span className="chip chip-warn">{a.allergen}</span></h3>
                                    {<p className="small">From its own ingredients: <strong>
                                            {", ".join(a.direct)}
                                        </strong></p>
                                        if len(a.direct) > 0
                                        else None}
                                    {<p className="small">Brought in by: {[
                                            <span
                                                key={v}
                                                className="chip chip-info"
                                                style={{"marginRight": "0.3rem"}}
                                            >{v}</span>
                                            for v in a.via
                                        ]}</p>
                                        if len(a.via) > 0
                                        else None}
                                    <details>
                                        <summary className="small muted">How it gets in ({len(
                                                a.paths
                                            )})</summary>
                                        <ul className="list-plain">
                                            {[
                                                <li key={p} className="path">{p}</li>
                                                for p in a.paths
                                            ]}
                                        </ul>
                                    </details>
                                </div>
                                for a in d.allergens
                            ]}
                        </div>}
                </div>
                {<div className="card">
                    <h2>✨ Substitutes</h2>
                    <p
                        className="muted small"
                    >Pick an allergen and AI suggests replacements for the ingredients that bring it in.</p>
                    <div className="row-actions">
                        <select
                            name="sub_allergen"
                            aria-label="Allergen"
                            style={{"maxWidth": "12rem"}}
                            value={sub_allergen}
                            onChange={lambda (e: any) { sub_allergen = e.target.value; }}
                        >
                            <option value="">Choose an allergen…</option>
                            {[
                                <option key={a.allergen} value={a.allergen}>{a.allergen}</option>
                                for a in d.allergens
                            ]}
                        </select>
                        <button className="btn btn-primary" onClick={ask_ai} disabled={sub_loading}>
                            {"Asking AI…" if sub_loading else "Suggest substitutes"}
                        </button>
                    </div>
                    {<div className="loading-inline" role="status"><span
                            className="spinner"
                        /> AI is thinking about substitutes…</div>
                        if sub_loading
                        else None}
                    {<div style={{"marginTop": "0.75rem"}}>
                        <ErrorBox message={sub_error} retry={ask_ai} />
                    </div>
                        if sub_error != "" and not sub_loading
                        else None}
                    {[
                        <div key={str(n)} className="suggest">
                            <div className="suggest-head">
                                <span>{s.ingredient}</span>
                                <span className="arrow">→</span>
                                <span className="chip chip-ok">{s.substitute}</span>
                            </div>
                            <p className="small" style={{"margin": "0.3rem 0 0"}}>{s.reason}</p>
                            {<p className="path" style={{"margin": "0.2rem 0 0"}}>{s.path}</p>
                                if s.path != ""
                                else None}
                        </div>
                        for (n, s) in enumerate(sub_items)
                    ]}
                    {<p
                        className="hint"
                        style={{"marginTop": "0.5rem"}}
                    >Suggestions free of {sub_for}. Check labels before you cook.</p>
                        if len(sub_items) > 0 and not sub_loading
                        else None}
                </div>
                    if len(d.allergens) > 0
                    else None}
                <div className="card">
                    <h2>Used in</h2>
                    {<p className="muted">No other recipe uses this one.</p>
                        if len(d.used_in) == 0
                        else <ul className="list-plain">
                            {[
                                <li key={u.id}>
                                    <Link to={"/recipe/" + u.id}>{u.name}</Link>
                                    <span className="path">
                                        {"directly" if u.direct else u.path}
                                    </span>
                                </li>
                                for u in d.used_in
                            ]}
                        </ul>}
                </div>
                <div className="card">
                    <h2>Steps</h2>
                    {<p className="muted">No steps yet. Use Edit to add them.</p>
                        if len(d.steps) == 0
                        else <ol className="steps">
                            {[<li key={str(n)}>{s}</li> for (n, s) in enumerate(d.steps)]}
                        </ol>}
                </div>
            </div>
        </div>
    </section>;
}
