impl AllergenWhere(allergen: str, sources: list[AllergenSource]) -> JsxElement {
    mine = [s for s in sources if s.allergen == allergen];
    direct = sorted({s.ingredient for s in mine if s.via == ""});
    vias = sorted({s.via for s in mine if s.via != ""});
    return <li key={allergen}>
        <span className="chip">{allergen}</span>
        <div style={{"marginTop": "4px"}}>
            {<div className="meta">Directly, from <strong>{", ".join(direct)}</strong></div>
                if len(direct) > 0
                else None}
            {[
                <div key={v} className="meta">
                    Brought in by <strong>{v}</strong>{[
                        <div key={" → ".join(s.path)} className="path">{" → ".join(s.path)}</div>
                        for s in mine
                        if s.via == v
                    ]}</div>
                for v in vias
            ]}
        </div>
    </li>;
}

impl page(id: str) -> JsxPage {
    has detail: RecipeDetail | None = None;
    has loading: bool = True;
    has load_error: str = "";
    has ingredients: list[IngredientInfo] = [];
    has recipes: list[RecipeSummary] = [];
    has kind: str = "ingredient";
    has target: str = "";
    has qty: str = "";
    has add_error: str = "";
    has adding: bool = False;
    has editing: bool = False;
    has e_name: str = "";
    has e_servings: str = "";
    has e_steps: str = "";
    has edit_error: str = "";
    has saving: bool = False;
    has qty_edge: str = "";
    has qty_value: str = "";
    has use_error: str = "";

    async def load {
        loading = True;
        load_error = "";
        try {
            detail = await get_recipe(id);
            ingredients = await list_ingredients();
            recipes = await list_recipes();
        } except RemoteError as err {
            load_error = f"Couldn't load this recipe: {err.detail}";
        }
        loading = False;
    }

    async can with [id] entry {
        detail = None;
        editing = False;
        await load();
    }

    def start_edit(d: RecipeDetail) {
        e_name = d.name;
        e_servings = str(d.servings);
        e_steps = "\n".join(d.steps);
        edit_error = "";
        editing = True;
    }

    async def save_edit(e: any) {
        e.preventDefault();
        edit_error = "";
        count = 0;
        try {
            count = int(e_servings.strip());
        } except Exception {
            edit_error = "Servings must be a whole number.";
            return;
        }
        saving = True;
        try {
            detail = await update_recipe(id, e_name.strip(), count, e_steps.split("\n"));
            editing = False;
            recipes = await list_recipes();
        } except RemoteError as err {
            edit_error = err.detail;
        }
        saving = False;
    }

    async def add(e: any) {
        e.preventDefault();
        add_error = "";
        if target == "" {
            add_error = "Pick an ingredient or a recipe first.";
            return;
        }
        amount_given = 0.0;
        try {
            amount_given = float(qty.strip());
        } except Exception {
            add_error = "The quantity must be a number.";
            return;
        }
        if amount_given <= 0.0 {
            add_error = "The quantity must be more than 0.";
            return;
        }
        adding = True;
        try {
            detail = await add_use(id, kind, target, amount_given);
            qty = "";
            target = "";
        } except RemoteError as err {
            add_error = err.detail;
        }
        adding = False;
    }

    async def save_qty(edge_id: str) {
        use_error = "";
        amount_given = 0.0;
        try {
            amount_given = float(qty_value.strip());
        } except Exception {
            use_error = "The quantity must be a number.";
            return;
        }
        try {
            detail = await update_use(id, edge_id, amount_given);
            qty_edge = "";
        } except RemoteError as err {
            use_error = err.detail;
        }
    }

    async def drop_use(edge_id: str) {
        use_error = "";
        try {
            detail = await remove_use(id, edge_id);
        } except RemoteError as err {
            use_error = err.detail;
        }
    }

    async def drop_recipe {
        if detail is None {
            return;
        }
        if not window.confirm(f"Delete the recipe {detail.name}?") {
            return;
        }
        try {
            await delete_recipe(id);
            navigate("/recipes");
        } except RemoteError as err {
            use_error = err.detail;
        }
    }

    units = {i.id: i.unit for i in ingredients};
    choices = (
        [<option key={i.id} value={i.id}>{i.name} ({i.unit})</option> for i in ingredients]
            if kind == "ingredient"
            else [
                <option key={r.id} value={r.id}>{r.name} ({r.servings} servings)</option>
                for r in recipes
                if r.id != id
            ]
    );
    unit_label = (units.get(target, "") if kind == "ingredient" else "servings");

    if detail is None {
        return <div>
            <p><Link to="/recipes">← All recipes</Link></p>
            {<ErrorNote message={load_error} onRetry={load} />
                if load_error != ""
                else <Loading label="Loading the recipe…" />}
        </div>;
    }

    d = detail;

    return <div>
        <p style={{"margin": "0 0 8px"}}><Link to="/recipes">← All recipes</Link></p>
        <div className="page-head">
            <div>
                <h1>{d.name}</h1>
                <p className="sub">Makes {d.servings} {"serving"
                        if d.servings == 1
                        else "servings"}</p>
            </div>
            <div className="actions">
                <button
                    type="button"
                    className="ghost"
                    onClick={lambda { start_edit(d); }}
                >Edit details</button>
                <button type="button" className="danger" onClick={drop_recipe}>Delete</button>
            </div>
        </div>
        <ErrorNote message={load_error} onRetry={load} />
        {<div className="notice error" role="alert" style={{"marginBottom": "12px"}}>
            {use_error}
        </div>
            if use_error != ""
            else None}
        <div className="card" style={{"marginBottom": "16px"}}>
            <div className="stats">
                <div className="stat">
                    <span className="value">{money(d.cost_per_serving)}</span>
                    <span className="label">Cost per serving</span>
                </div>
                <div className="stat">
                    <span className="value">{money(d.cost_total)}</span>
                    <span className="label">Whole recipe</span>
                </div>
                <div className="stat">
                    <span className="value">{len(d.allergens)}</span>
                    <span className="label">Allergens</span>
                </div>
                <div className="stat">
                    <span className="value">{len(d.used_in)}</span>
                    <span className="label">Used in</span>
                </div>
            </div>
        </div>
        {<form className="card stack" style={{"marginBottom": "16px"}} onSubmit={save_edit}>
            <h2>Edit details</h2>
            <div className="row">
                <label className="field grow-2">Name
                        <input
                        value={e_name}
                        onInput={lambda (e: any) { e_name = e.target.value; }}
                    /></label>
                <label className="field">Servings
                        <input
                        inputMode="numeric"
                        value={e_servings}
                        onInput={lambda (e: any) { e_servings = e.target.value; }}
                    /></label>
            </div>
            <label className="field">Steps, one per line
                    <textarea
                    rows={6}
                    value={e_steps}
                    onInput={lambda (e: any) { e_steps = e.target.value; }}
                /></label>
            {<div className="notice error" role="alert">{edit_error}</div>
                if edit_error != ""
                else None}
            <div className="row">
                <button type="submit" disabled={saving}>{"Saving…" if saving else "Save"}</button>
                <button
                    type="button"
                    className="ghost shrink"
                    onClick={lambda { editing = False; }}
                >Cancel</button>
            </div>
        </form>
            if editing
            else None}
        <div className="grid-2">
            <div className="stack">
                <section className="card">
                    <h2>What it uses</h2>
                    {<p
                        className="empty"
                    >It uses nothing yet. Add an ingredient or a recipe below.</p>
                        if len(d.uses) == 0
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
                                        <tr key={u.edge_id}>
                                            <td>
                                                {<Link to={"/recipe/" + u.target_id}>{u.name}</Link>
                                                    if u.kind == "recipe"
                                                    else <span>{u.name}</span>}
                                                {<span className="meta"> · recipe</span>
                                                    if u.kind == "recipe"
                                                    else None}
                                            </td>
                                            <td className="num">
                                                {<span
                                                    className="inline-form"
                                                    style={{"justifyContent": "flex-end"}}
                                                >
                                                    <input
                                                        style={{"width": "90px"}}
                                                        inputMode="decimal"
                                                        value={qty_value}
                                                        onInput={lambda (e: any) { qty_value = e.target.value; }}
                                                    />
                                                    <button
                                                        type="button"
                                                        className="small"
                                                        onClick={lambda { save_qty(u.edge_id) }}
                                                    >Save</button>
                                                </span>
                                                    if qty_edge == u.edge_id
                                                    else <span>{amount(u.quantity, u.unit)}</span>}
                                            </td>
                                            <td className="num">{money(u.cost)}</td>
                                            <td>
                                                <div className="actions">
                                                    <button
                                                        type="button"
                                                        className="ghost small"
                                                        onClick={lambda {
                                                            qty_edge = u.edge_id;
                                                            qty_value = str(u.quantity);
                                                        }}
                                                    >Change</button>
                                                    <button
                                                        type="button"
                                                        className="danger small"
                                                        onClick={lambda { drop_use(u.edge_id) }}
                                                    >Remove</button>
                                                </div>
                                            </td>
                                        </tr>
                                        for u in d.uses
                                    ]}
                                </tbody>
                            </table>
                        </div>}
                    <form
                        className="stack"
                        style={{"marginTop": "14px", "borderTop": "1px solid var(--border)", "paddingTop": "14px"}}
                        onSubmit={add}
                    >
                        <h3>Add to this recipe</h3>
                        <div className="tabs" style={{"marginBottom": "0"}}>
                            <button
                                type="button"
                                className={"on" if kind == "ingredient" else ""}
                                onClick={lambda {
                                    kind = "ingredient";
                                    target = "";
                                    add_error = "";
                                }}
                            >An ingredient</button>
                            <button
                                type="button"
                                className={"on" if kind == "recipe" else ""}
                                onClick={lambda {
                                    kind = "recipe";
                                    target = "";
                                    add_error = "";
                                }}
                            >Another recipe</button>
                        </div>
                        <div className="row">
                            <label className="field grow-2">
                                {"Ingredient" if kind == "ingredient" else "Recipe"}
                                <select
                                    value={target}
                                    onChange={lambda (e: any) { target = e.target.value; }}
                                ><option value="">Choose…</option>{choices}</select>
                            </label>
                            <label className="field">Quantity{(" (" + unit_label + ")")
                                    if unit_label != ""
                                    else ""}<input
                                    inputMode="decimal"
                                    value={qty}
                                    placeholder={"servings" if kind == "recipe" else "amount"}
                                    onInput={lambda (e: any) { qty = e.target.value; }}
                                /></label>
                            <button type="submit" className="shrink" disabled={adding}>
                                {"Adding…" if adding else "Add"}
                            </button>
                        </div>
                        {<p className="hint" style={{"margin": "0"}}>Your larder is empty. <Link
                                to="/"
                            >Add ingredients</Link> first.</p>
                            if kind == "ingredient" and len(ingredients) == 0
                            else None}
                        {<div className="notice error" role="alert">{add_error}</div>
                            if add_error != ""
                            else None}
                    </form>
                </section>
                <section className="card">
                    <h2>Steps</h2>
                    {<p className="empty">No steps yet.</p>
                        if len(d.steps) == 0
                        else <ol className="steps">
                            {[<li key={str(n)}>{s}</li> for (n, s) in enumerate(d.steps)]}
                        </ol>}
                </section>
            </div>
            <div className="stack">
                <section className="card">
                    <h2>Allergens</h2>
                    {<p className="meta">None of the six allergens, at any depth.</p>
                        if len(d.allergens) == 0
                        else <ul className="list">
                            {[
                                <AllergenWhere key={a} allergen={a} sources={d.sources} />
                                for a in d.allergens
                            ]}
                        </ul>}
                </section>
                <section className="card">
                    <h2>Used in</h2>
                    {<p className="meta">No recipe uses {d.name}.</p>
                        if len(d.used_in) == 0
                        else <ul className="list">
                            {[
                                <li key={u.id}>
                                    <Link to={"/recipe/" + u.id}>{u.name}</Link>
                                    <span className="meta">
                                        {" · directly"
                                            if u.depth == 1
                                            else " · through " + " → ".join(u.path[1:-1])}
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
