impl fmt_money(x: float) -> str {
    return f"{x:,.2f}";
}

impl fmt_qty(x: float) -> str {
    return f"{x:,.3f}".rstrip("0").rstrip(".");
}

impl unit_label(qty: float, unit: str) -> str {
    if qty == 1.0 {
        return "serving" if unit == "servings" else unit;
    }
    return "pieces" if unit == "piece" else unit;
}

impl page(id: str) -> JsxPage {
    has r: RecipeDetail | None = None;
    has loading: bool = True;
    has load_error: str = "";
    has ings: list[IngredientInfo] = [];
    has recs: list[RecipeCard] = [];
    has kind: str = "ingredient";
    has target: str = "";
    has qty: str = "";
    has use_error: str = "";
    has use_busy: bool = False;
    has edit_id: str = "";
    has edit_qty: str = "";
    has editing: bool = False;
    has e_name: str = "";
    has e_servings: str = "";
    has e_steps: str = "";
    has edit_error: str = "";
    has notice: str = "";
    has sub_allergen: str = "";
    has subs: list[Substitute] = [];
    has sub_busy: bool = False;
    has sub_error: str = "";
    has sub_for: str = "";

    async def load {
        loading = True;
        load_error = "";
        try {
            r = await get_recipe(id);
            ings = await list_ingredients();
            recs = await list_recipes();
        } except RemoteError as e {
            load_error = e.detail;
        }
        loading = False;
    }

    async can with [id] entry {
        editing = False;
        notice = "";
        use_error = "";
        subs = [];
        sub_error = "";
        sub_for = "";
        sub_allergen = "";
        await load();
    }

    async def ask_subs {
        picked = sub_allergen;
        if picked == "" and r is not None and len(r.allergens) > 0 {
            picked = r.allergens[0].allergen;
        }
        if picked == "" {
            return;
        }
        sub_error = "";
        sub_busy = True;
        subs = [];
        sub_for = picked;
        try {
            subs = await suggest_substitutes(id, picked);
        } except RemoteError as e {
            sub_error = e.detail or "The AI couldn't answer just now.";
        }
        sub_busy = False;
    }

    async def refresh_lists {
        try {
            recs = await list_recipes();
        } except RemoteError {
            recs = recs;
        }
    }

    async def add(e: any) {
        e.preventDefault();
        use_error = "";
        notice = "";
        if target == "" {
            use_error = "Pick "
                + ("an ingredient" if kind == "ingredient" else "a recipe")
                + " to use.";
            return;
        }
        amount = 0.0;
        try {
            amount = float(qty.strip());
        } except ValueError {
            use_error = "The quantity is a number above zero.";
            return;
        }
        use_busy = True;
        try {
            r = await add_use(id, kind, target, amount);
            target = "";
            qty = "";
            await refresh_lists();
        } except RemoteError as err {
            use_error = err.detail;
        }
        use_busy = False;
    }

    async def save_qty(line: UseLine) {
        use_error = "";
        amount = 0.0;
        try {
            amount = float(edit_qty.strip());
        } except ValueError {
            use_error = "The quantity is a number above zero.";
            return;
        }
        try {
            r = await add_use(id, line.kind, line.id, amount);
            edit_id = "";
            await refresh_lists();
        } except RemoteError as err {
            use_error = err.detail;
        }
    }

    async def drop(line: UseLine) {
        use_error = "";
        try {
            r = await remove_use(id, line.kind, line.id);
            await refresh_lists();
        } except RemoteError as err {
            use_error = err.detail;
        }
    }

    def start_edit {
        if r is not None {
            e_name = r.name;
            e_servings = str(r.servings);
            e_steps = "\n".join(r.steps);
            edit_error = "";
            editing = True;
        }
    }

    async def save_edit(e: any) {
        e.preventDefault();
        edit_error = "";
        count = 0;
        try {
            count = int(e_servings.strip());
        } except ValueError {
            edit_error = "Servings is a whole number, such as 4.";
            return;
        }
        try {
            r = await update_recipe(id, e_name, count, e_steps.split("\n"));
            editing = False;
            notice = "Saved.";
        } except RemoteError as err {
            edit_error = err.detail;
        }
    }

    async def remove_recipe {
        if r is None {
            return;
        }
        if not window.confirm(f"Delete {r.name}? This can't be undone.") {
            return;
        }
        try {
            await delete_recipe(id);
            navigate("/");
        } except RemoteError as err {
            notice = "";
            edit_error = err.detail;
            editing = False;
            use_error = err.detail;
        }
    }

    if loading and r is None {
        return <section className="page"><p className="muted">Loading the recipe…</p></section>;
    }
    if r is None {
        return <section className="page">
            <Link to="/">← Recipes</Link>
            <div className="alert error" role="alert">
                <span>{load_error or "This recipe could not be found."}</span>
                <button className="small" onClick={load}>Retry</button>
            </div>
        </section>;
    }
    d: RecipeDetail = r;
    options = [i for i in ings] if kind == "ingredient" else [];
    rec_options = [x for x in recs if x.id != d.id] if kind == "recipe" else [];
    unit_of = "";
    for i in ings {
        if i.id == target {
            unit_of = i.unit;
        }
    }
    if kind == "recipe" {
        unit_of = "servings";
    }
    return <section className="page">
        <Link to="/" className="back">← Recipes</Link>
        <div className="page-head">
            <div>
                <h1>{d.name}</h1>
                <p className="muted">
                    {f"Makes {d.servings} serving" + ("" if d.servings == 1 else "s")}
                </p>
            </div>
            <div className="actions">
                <button onClick={start_edit}>Edit</button>
                <button className="ghost danger" onClick={remove_recipe}>Delete</button>
            </div>
        </div>
        {<p className="alert ok" role="status">{notice}</p> if notice != "" else None}
        {<form className="card stack" onSubmit={save_edit} aria-label="Edit recipe">
            <h2>Edit recipe</h2>
            <div className="row2">
                <label className="field">
                    <span>Name</span>
                    <input
                        name="e_name"
                        value={e_name}
                        onInput={lambda (e: any) { e_name = e.target.value; }}
                    />
                </label>
                <label className="field">
                    <span>Servings it makes</span>
                    <input
                        name="e_servings"
                        inputMode="numeric"
                        value={e_servings}
                        onInput={lambda (e: any) { e_servings = e.target.value; }}
                    />
                </label>
            </div>
            <label className="field">
                <span>Steps, one per line</span>
                <textarea
                    name="e_steps"
                    rows={8}
                    value={e_steps}
                    onInput={lambda (e: any) { e_steps = e.target.value; }}
                />
            </label>
            {<p className="alert error" role="alert">{edit_error}</p> if edit_error != "" else None}
            <div className="actions">
                <button className="primary" type="submit">Save</button>
                <button
                    type="button"
                    className="ghost"
                    onClick={lambda { editing = False; }}
                >Cancel</button>
            </div>
        </form>
            if editing
            else None}
        <div className="stats">
            <div className="stat card">
                <span className="muted small">Cost per serving</span>
                <strong className="big-num">{fmt_money(d.cost_per_serving)}</strong>
            </div>
            <div className="stat card">
                <span className="muted small">Whole recipe</span>
                <strong className="big-num">{fmt_money(d.total_cost)}</strong>
            </div>
            <div className="stat card">
                <span className="muted small">Allergens</span>
                <strong className="big-num">
                    {str(len(d.allergens)) if len(d.allergens) > 0 else "None"}
                </strong>
            </div>
        </div>
        <div className="cols">
            <div className="stack">
                <div className="card stack">
                    <h2>Uses</h2>
                    {<p
                        className="muted"
                    >Nothing yet. Add the ingredients and recipes this one uses below.</p>
                        if len(d.uses) == 0
                        else (<ul className="list uses">
                            {[
                                <li key={u.kind + u.id} className="use">
                                    <div className="item-main">
                                        {<Link to={"/recipe/" + u.id} className="item-name">
                                            {u.name}
                                        </Link>
                                            if u.kind == "recipe"
                                            else <span className="item-name">{u.name}</span>}
                                        <span className="muted small">
                                            {("recipe · " if u.kind == "recipe" else "")
                                                + f"{fmt_money(u.cost)}"}
                                        </span>
                                        <div className="tags">
                                            {[
                                                <span key={a} className="tag">{a}</span>
                                                for a in u.allergens
                                            ]}
                                        </div>
                                    </div>
                                    {<span className="qty-edit">
                                        <input
                                            aria-label={"Quantity of " + u.name}
                                            inputMode="decimal"
                                            value={edit_qty}
                                            onInput={lambda (e: any) { edit_qty = e.target.value; }}
                                            onKeyDown={lambda (e: any) { save_qty(u) if e.key == "Enter" else None }}
                                        />
                                        <button
                                            className="small primary"
                                            onClick={lambda { save_qty(u) }}
                                        >Save</button>
                                    </span>
                                        if edit_id == u.kind + u.id
                                        else (<button
                                            className="qty ghost small"
                                            title="Change the quantity"
                                            onClick={lambda {
                                                edit_id = u.kind + u.id;
                                                edit_qty = fmt_qty(u.qty);
                                            }}
                                        >
                                            {fmt_qty(u.qty) + " " + unit_label(u.qty, u.unit)}
                                        </button>)}
                                    <button
                                        className="ghost small danger"
                                        aria-label={"Remove " + u.name}
                                        onClick={lambda { drop(u) }}
                                    >Remove</button>
                                </li>
                                for u in d.uses
                            ]}
                        </ul>)}
                    <form className="add-use stack" onSubmit={add} aria-label="Add what it uses">
                        <div className="seg small-seg" role="tablist">
                            <button
                                type="button"
                                role="tab"
                                aria-selected={kind == "ingredient"}
                                className={"seg-btn" + (" on" if kind == "ingredient" else "")}
                                onClick={lambda {
                                    kind = "ingredient";
                                    target = "";
                                    use_error = "";
                                }}
                            >Ingredient</button>
                            <button
                                type="button"
                                role="tab"
                                aria-selected={kind == "recipe"}
                                className={"seg-btn" + (" on" if kind == "recipe" else "")}
                                onClick={lambda {
                                    kind = "recipe";
                                    target = "";
                                    use_error = "";
                                }}
                            >Recipe</button>
                        </div>
                        <div className="add-row">
                            <select
                                name="target"
                                aria-label={"Ingredient to use" if kind == "ingredient" else "Recipe to use"}
                                value={target}
                                onChange={lambda (e: any) { target = e.target.value; }}
                            >
                                <option value="">
                                    {"Choose an ingredient…"
                                        if kind == "ingredient"
                                        else "Choose a recipe…"}
                                </option>
                                {[
                                    <option key={i.id} value={i.id}>
                                        {i.name + " (" + i.unit + ")"}
                                    </option>
                                    for i in options
                                ]}
                                {[
                                    <option key={x.id} value={x.id}>{x.name}</option>
                                    for x in rec_options
                                ]}
                            </select>
                            <input
                                name="qty"
                                className="qty-in"
                                inputMode="decimal"
                                aria-label="Quantity"
                                placeholder={unit_of or "qty"}
                                value={qty}
                                onInput={lambda (e: any) { qty = e.target.value; }}
                            />
                            <button
                                className="primary"
                                type="submit"
                                disabled={use_busy}
                            >Add</button>
                        </div>
                        {<p className="hint">
                            {"Quantity in " + unit_of + "."
                                if unit_of != "" and kind == "ingredient"
                                else "Quantity in servings of that recipe."}
                        </p>
                            if kind == "recipe" or unit_of != ""
                            else None}
                        {<p className="hint">Your larder is empty. <Link
                                to="/larder"
                            >Add ingredients</Link> first.</p>
                            if kind == "ingredient" and len(ings) == 0
                            else None}
                        {<p className="alert error" role="alert">{use_error}</p>
                            if use_error != ""
                            else None}
                    </form>
                </div>
                <div className="card stack">
                    <h2>Steps</h2>
                    {<ol className="steps">
                        {[<li key={str(n)}>{s}</li> for (n, s) in enumerate(d.steps)]}
                    </ol>
                        if len(d.steps) > 0
                        else <p className="muted">No steps yet. Use Edit to write them.</p>}
                </div>
            </div>
            <div className="stack">
                <div className="card stack">
                    <h2>Allergens</h2>
                    {<p className="muted">None of the six, however deep it goes.</p>
                        if len(d.allergens) == 0
                        else (<ul className="list allergens">
                            {[
                                <li key={a.allergen} className="allergen">
                                    <span className="tag">{a.allergen}</span>
                                    <div>
                                        <p>{"From " + ", ".join(a.brought_by)}</p>
                                        <ul className="paths">
                                            {[
                                                <li key={" › ".join(p)} className="muted small">
                                                    {" › ".join(p)}
                                                </li>
                                                for p in a.paths
                                            ]}
                                        </ul>
                                    </div>
                                </li>
                                for a in d.allergens
                            ]}
                        </ul>)}
                    {<div className="subs stack">
                        <h3>Substitutes</h3>
                        <div className="add-row subs-row">
                            <select
                                aria-label="Allergen to avoid"
                                value={sub_allergen or d.allergens[0].allergen}
                                disabled={sub_busy}
                                onChange={lambda (e: any) { sub_allergen = e.target.value; }}
                            >
                                {[
                                    <option key={a.allergen} value={a.allergen}>
                                        {"Without " + a.allergen}
                                    </option>
                                    for a in d.allergens
                                ]}
                            </select>
                            <button className="primary" onClick={ask_subs} disabled={sub_busy}>
                                {"Asking…" if sub_busy else "Ask AI"}
                            </button>
                        </div>
                        {<p className="alert warn" role="status" aria-live="polite">
                            <span><span
                                    className="spinner"
                                    aria-hidden="true"
                                ></span> {"AI is finding swaps for " + sub_for + "…"}</span>
                        </p>
                            if sub_busy
                            else None}
                        {<div className="alert error" role="alert">
                            <span>{sub_error}</span>
                            <button className="small" onClick={ask_subs}>Retry</button>
                        </div>
                            if sub_error != ""
                            else None}
                        {<ul className="list sub-list">
                            {[
                                <li key={str(n)} className="sub">
                                    <p><strong>{s.ingredient}</strong> <span
                                            className="muted small"
                                        >{("in " + s.via) if s.via != "" else ""}</span></p>
                                    <p>{"→ " + s.substitute}</p>
                                    <p className="muted small">{s.reason}</p>
                                </li>
                                for (n, s) in enumerate(subs)
                            ]}
                        </ul>
                            if len(subs) > 0 and not sub_busy
                            else None}
                        {<p className="hint">
                            {"Suggestions to avoid "
                                + sub_for
                                + ". AI can be wrong: check labels before cooking for someone with "
                                    "an allergy."}
                        </p>
                            if len(subs) > 0 and not sub_busy
                            else None}
                    </div>
                        if len(d.allergens) > 0
                        else None}
                </div>
                <div className="card stack">
                    <h2>Used in</h2>
                    {<p className="muted">No other recipe uses this one.</p>
                        if len(d.used_in) == 0
                        else (<ul className="list">
                            {[
                                <li key={u.id} className="used-in">
                                    <Link to={"/recipe/" + u.id}>{u.name}</Link>
                                    <span className="muted small">
                                        {"directly" if u.direct else "through " + u.via}
                                    </span>
                                </li>
                                for u in d.used_in
                            ]}
                        </ul>)}
                </div>
            </div>
        </div>
    </section>;
}
