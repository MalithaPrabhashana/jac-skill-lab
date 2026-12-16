impl UsedInList(items: list[UsedInView]) -> JsxElement {
    if len(items) == 0 {
        return <p className="muted small">No other recipe uses this one.</p>;
    }
    return <ul className="list">
        {[
            <li key={u.id}>
                <Link to={"/recipe/" + u.id}>{u.name}</Link>
                <div className="path">
                    {"uses it directly" if u.depth == 1 else "via " + " › ".join(u.path[1:-1])}
                </div>
            </li>
            for u in items
        ]}
    </ul>;
}

impl AllergenList(infos: list[AllergenInfo]) -> JsxElement {
    if len(infos) == 0 {
        return <p className="muted small">No allergens from the list, however deep.</p>;
    }
    return <ul className="list">
        {[
            <li key={a.allergen}>
                <div className="spread">
                    <span className="tag">{a.allergen}</span>
                    <span className="small muted">
                        {"brought in by "
                            + ", ".join((["its own ingredients"] if a.direct else []) + a.via)}
                    </span>
                </div>
                {[
                    <div key={" › ".join(s.path)} className="path">
                        {("via " + " › ".join(s.path))
                            if s.via != ""
                            else "directly: " + s.ingredient}
                    </div>
                    for s in a.sources
                ]}
            </li>
            for a in infos
        ]}
    </ul>;
}

impl page(id: str) -> JsxPage {
    has r: RecipeDetail | None = None;
    has loading: bool = True;
    has error: str = "";
    has options: list[UseOption] = [];
    has pick: str = "";
    has amount: str = "";
    has use_error: str = "";
    has adding: bool = False;
    has editing_use: str = "";
    has use_qty: str = "";
    has editing: bool = False;
    has e_name: str = "";
    has e_servings: str = "";
    has e_steps: str = "";
    has edit_error: str = "";
    has busy: bool = False;

    async def load {
        loading = True;
        error = "";
        try {
            r = await get_recipe(id);
            options = await use_options(id);
        } except RemoteError as e {
            error = "Couldn't load this recipe: " + e.detail;
        }
        loading = False;
    }

    async can with [id] entry {
        editing = False;
        pick = "";
        use_error = "";
        await load();
    }

    picked = [o for o in options if o.kind + ":" + o.id == pick];
    pick_unit = (picked[0].unit if picked[0].kind == "ingredient" else "servings")
        if len(picked) > 0
        else "";

    async def add(e: any) {
        e.preventDefault();
        if len(picked) == 0 {
            use_error = "Choose an ingredient or a recipe.";
            return;
        }
        q = float(amount) if amount.strip() != "" else 0.0;
        if not (q > 0) {
            use_error = "Enter a quantity more than 0.";
            return;
        }
        adding = True;
        use_error = "";
        try {
            r = await add_use(id, picked[0].kind, picked[0].id, q);
            pick = "";
            amount = "";
        } except RemoteError as err {
            use_error = err.detail;
        }
        adding = False;
    }

    async def save_qty(use_id: str) {
        q = float(use_qty) if use_qty.strip() != "" else 0.0;
        if not (q > 0) {
            use_error = "Enter a quantity more than 0.";
            return;
        }
        try {
            r = await set_use_qty(id, use_id, q);
            editing_use = "";
            use_error = "";
        } except RemoteError as err {
            use_error = err.detail;
        }
    }

    async def drop(use_id: str) {
        try {
            r = await remove_use(id, use_id);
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
        n = int(e_servings) if e_servings.strip().isdigit() else 0;
        if n < 1 {
            edit_error = "Servings must be a whole number of 1 or more.";
            return;
        }
        busy = True;
        try {
            r = await update_recipe(id, e_name, n, e_steps.split("\n"));
            editing = False;
            edit_error = "";
        } except RemoteError as err {
            edit_error = err.detail;
        }
        busy = False;
    }

    async def remove_recipe {
        if r is None {
            return;
        }
        note = f" {len(r.used_in)} other recipe(s) use it and will lose it."
            if len(r.used_in) > 0
            else "";
        if not window.confirm(f"Delete {r.name}?{note}") {
            return;
        }
        try {
            await delete_recipe(id);
            navigate("/recipes");
        } except RemoteError as err {
            error = "Couldn't delete it: " + err.detail;
        }
    }

    if loading and r is None {
        return <Loading />;
    }
    if r is None {
        return <section>
            <ErrorNote message={error} onRetry={load} />
            <p><Link to="/recipes">Back to recipes</Link></p>
        </section>;
    }

    return <section>
        <p className="small" style={{"margin": "0 0 0.5rem"}}>
            <Link to="/recipes">← Recipes</Link>
        </p>
        <ErrorNote message={error} onRetry={load} />
        {<form className="card stack" onSubmit={save_edit}>
            <h2>Edit recipe</h2>
            <div className="row" style={{"alignItems": "flex-end"}}>
                <label className="field" style={{"flex": "2 1 220px"}}>
                        Name
                        <input
                        value={e_name}
                        onInput={lambda (e: any) { e_name = e.target.value; }}
                    /></label>
                <label className="field" style={{"flex": "0 1 110px"}}>
                        Servings
                        <input
                        type="number"
                        min="1"
                        step="1"
                        value={e_servings}
                        onInput={lambda (e: any) { e_servings = e.target.value; }}
                    /></label>
            </div>
            <label className="field">
                    Steps, one per line
                    <textarea
                    rows={8}
                    value={e_steps}
                    onInput={lambda (e: any) { e_steps = e.target.value; }}
                /></label>
            {<div className="notice error" role="alert">{edit_error}</div>
                if edit_error != ""
                else None}
            <div className="row">
                <button type="submit" className="primary" disabled={busy}>
                    {"Saving…" if busy else "Save"}
                </button>
                <button type="button" onClick={lambda { editing = False; }}>Cancel</button>
            </div>
        </form>
            if editing
            else <div className="page-head">
                <div>
                    <h1>{r.name}</h1>
                    <p>
                        {f"Serves {r.servings} · {money(r.cost_per_serving)} per serving · "
                            f"{money(r.total_cost)} in all"}
                    </p>
                </div>
                <div className="row">
                    <button onClick={start_edit}>Edit</button>
                    <button className="danger" onClick={remove_recipe}>Delete</button>
                </div>
            </div>}
        <div className="grid two" style={{"marginTop": "1rem", "alignItems": "start"}}>
            <div>
                <div className="card">
                    <h2>Uses</h2>
                    {<p
                        className="muted small"
                    >Nothing yet. Add ingredients or other recipes below.</p>
                        if len(r.uses) == 0
                        else <div className="table-wrap">
                            <table>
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
                                        <tr key={u.id}>
                                            <td>
                                                {<Link to={"/recipe/" + u.target_id}>{u.name}</Link>
                                                    if u.kind == "recipe"
                                                    else <span>{u.name}</span>}
                                                {<span
                                                    className="tag plain"
                                                    style={{"marginLeft": "0.4rem"}}
                                                >recipe</span>
                                                    if u.kind == "recipe"
                                                    else None}
                                                <div><AllergenTags allergens={u.allergens} /></div>
                                            </td>
                                            <td className="num">
                                                {<span className="row end">
                                                    <input
                                                        type="number"
                                                        min="0"
                                                        step="any"
                                                        style={{"width": "5.5rem"}}
                                                        aria-label={"Quantity of " + u.name}
                                                        value={use_qty}
                                                        onInput={lambda (e: any) { use_qty = e.target.value; }}
                                                    />
                                                    <button
                                                        className="link"
                                                        onClick={lambda { save_qty(u.id) }}
                                                    >Save</button>
                                                </span>
                                                    if editing_use == u.id
                                                    else <button
                                                        className="link"
                                                        title="Change quantity"
                                                        onClick={lambda {
                                                            editing_use = u.id;
                                                            use_qty = str(u.qty);
                                                        }}
                                                    >{qty(u.qty)} {u.unit}</button>}
                                            </td>
                                            <td className="num">{money(u.cost)}</td>
                                            <td className="num">
                                                <button
                                                    className="link danger"
                                                    aria-label={"Remove " + u.name}
                                                    onClick={lambda { drop(u.id) }}
                                                >✕</button>
                                            </td>
                                        </tr>
                                        for u in r.uses
                                    ]}
                                </tbody>
                            </table>
                        </div>}
                    <form
                        onSubmit={add}
                        className="row"
                        style={{"marginTop": "0.75rem", "alignItems": "flex-end"}}
                    >
                        <label className="field" style={{"flex": "2 1 200px"}}>
                            Add
                            <select
                                value={pick}
                                onChange={lambda (e: any) { pick = e.target.value; }}
                            >
                                <option value="">Choose…</option>
                                <optgroup label="Ingredients">
                                    {[
                                        <option
                                            key={o.id}
                                            value={"ingredient:" + o.id}
                                        >{o.name} ({o.unit})</option>
                                        for o in options
                                        if o.kind == "ingredient"
                                    ]}
                                </optgroup>
                                <optgroup label="Recipes">
                                    {[
                                        <option key={o.id} value={"recipe:" + o.id}>
                                            {o.name}
                                        </option>
                                        for o in options
                                        if o.kind == "recipe"
                                    ]}
                                </optgroup>
                            </select></label>
                        <label className="field" style={{"flex": "1 1 90px"}}>
                            {"Quantity" + (" (" + pick_unit + ")" if pick_unit != "" else "")}
                            <input
                                type="number"
                                min="0"
                                step="any"
                                value={amount}
                                onInput={lambda (e: any) { amount = e.target.value; }}
                            />
                        </label>
                        <button type="submit" className="primary" disabled={adding}>
                            {"Adding…" if adding else "Add"}
                        </button>
                    </form>
                    {<div className="notice error" role="alert" style={{"marginTop": "0.75rem"}}>
                        {use_error}
                    </div>
                        if use_error != ""
                        else None}
                    {<p className="muted small">Your larder is empty. <Link
                            to="/larder"
                        >Add ingredients</Link> first.</p>
                        if len(options) == 0
                        else None}
                </div>
                <div className="card">
                    <h2>Steps</h2>
                    {<p className="muted small">No steps yet. Use Edit to write them.</p>
                        if len(r.steps) == 0
                        else <ol className="steps">
                            {[<li key={str(n)}>{s}</li> for (n, s) in enumerate(r.steps)]}
                        </ol>}
                </div>
            </div>
            <div>
                <div className="card">
                    <h2>Cost</h2>
                    <div className="spread">
                        <div>
                            <div className="muted small">Per serving</div>
                            <div className="big">{money(r.cost_per_serving)}</div>
                        </div>
                        <div style={{"textAlign": "right"}}>
                            <div className="muted small">
                                {f"Whole recipe ({r.servings} servings)"}
                            </div>
                            <div className="big">{money(r.total_cost)}</div>
                        </div>
                    </div>
                </div>
                <div className="card"><h2>Allergens</h2><AllergenList infos={r.allergens} /></div>
                <Substitutes
                    key={id}
                    recipe_id={id}
                    allergens={[a.allergen for a in r.allergens]}
                />
                <div className="card"><h2>Used in</h2><UsedInList items={r.used_in} /></div>
            </div>
        </div>
    </section>;
}
