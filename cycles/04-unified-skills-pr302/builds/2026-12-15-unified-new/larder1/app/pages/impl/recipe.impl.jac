impl UseRow(
    line: UseLine, onSave: Callable[[UseLine, float], any], onRemove: Callable[[UseLine], any]
) -> JsxElement {
    has amount: str = String(line.qty);
    has dirty: bool = False;

    def changed(e: any) {
        amount = e.target.value;
        dirty = True;
    }

    def commit_qty {
        value = parseFloat(amount);
        if dirty and not isNaN(value) and value > 0 {
            dirty = False;
            onSave(line, value);
        }
    }

    def on_key(e: any) {
        if e.key == "Enter" {
            e.preventDefault();
            commit_qty();
        }
    }

    return <tr>
        <td data-label="Uses">
            {<Link to={"/recipe/" + line.id}><strong>{line.name}</strong></Link>
                if line.kind == "recipe"
                else <strong>{line.name}</strong>}
            {" "}
            <span className={"badge " + line.kind}>{line.kind}</span>
        </td>
        <td data-label="Quantity" className="qty-cell">
            <input
                className="qty-input"
                type="number"
                min="0"
                step="any"
                aria-label={"Quantity of " + line.name}
                value={amount}
                onInput={changed}
                onBlur={commit_qty}
                onKeyDown={on_key}
            />
            <span className="muted unit">{line.unit}</span>
        </td>
        <td data-label="Cost" className="num">{money(line.cost)}</td>
        <td data-label="Allergens"><AllergenChips items={line.allergens} empty="—" /></td>
        <td className="row-actions">
            <button
                className="btn ghost small danger"
                onClick={lambda { onRemove(line) }}
            >Remove</button>
        </td>
    </tr>;
}

impl SwapPanel(recipe_id: str, allergens: list[str]) -> JsxElement {
    has allergen: str = "";
    has asking: bool = False;
    has error: str = "";
    has result: SubstituteResult | None = None;

    async def ask {
        chosen = allergen if allergen != "" else (allergens[0] if len(allergens) > 0 else "");
        if chosen == "" {
            return;
        }
        allergen = chosen;
        asking = True;
        error = "";
        result = None;
        try {
            got: SubstituteResult = await suggest_substitutes(recipe_id, chosen);
            if got.ok {
                result = got;
            } else {
                error = got.error;
            }
        } except RemoteError as err {
            error = "Could not reach Larder: " + err.detail;
        }
        asking = False;
    }

    can with [recipe_id] entry {
        allergen = "";
        result = None;
        error = "";
    }

    if len(allergens) == 0 {
        return <div className="card">
            <h2>✨ Allergen substitutes</h2>
            <p
                className="muted"
            >This recipe contains none of the allergens Larder tracks, so there is nothing to swap.</p>
        </div>;
    }
    current = allergen if allergen != "" else allergens[0];
    return <div className="card swaps">
        <h2>✨ Allergen substitutes</h2>
        <p
            className="muted"
        >Pick an allergen and AI suggests swaps for the ingredients that bring it in, at any depth.</p>
        <div className="row">
            <select
                name="swap-allergen"
                aria-label="Allergen"
                className="narrow"
                value={current}
                disabled={asking}
                onChange={lambda (e: any) {
                    allergen = e.target.value;
                    result = None;
                    error = "";
                }}
            >{[<option key={a} value={a}>{a}</option> for a in allergens]}</select>
            <button className="btn primary" disabled={asking} onClick={ask}>
                {"Asking AI…" if asking else "Suggest substitutes"}
            </button>
        </div>
        {<Loading label={"AI is finding " + current + "-free swaps…"} /> if asking else None}
        <Notice message={error} onRetry={ask} />
        {<div className="stack top-gap">
            {<p className="muted">{result.error}</p>
                if result is not None and result.error != ""
                else None}
            {<p className="muted">The AI had no suggestions this time. Try again.</p>
                if result is not None and result.error == "" and len(result.suggestions) == 0
                else None}
            <ul className="list swap-list">
                {[
                    <li key={str(i)}>
                        <div className="stack tight">
                            <span>Replace <strong>{s.ingredient}</strong>{(" (in " + s.within + ")")
                                    if s.within != ""
                                    else ""}{" "}with <strong className="accent">
                                    {s.substitute}
                                </strong></span>
                            <span className="path">{s.reason}</span>
                        </div>
                    </li>
                    for (i, s) in enumerate(result.suggestions if result is not None else [])
                ]}
            </ul>
        </div>
            if result is not None
            else None}
    </div>;
}

impl page(id: str) -> JsxPage {
    has detail: RecipeDetail | None = None;
    has loading: bool = True;
    has load_error: str = "";
    has options: list[UseOption] = [];
    has pick: str = "";
    has amount: str = "";
    has use_error: str = "";
    has adding: bool = False;
    has editing: bool = False;
    has edit_name: str = "";
    has edit_servings: str = "";
    has edit_steps: str = "";
    has edit_error: str = "";
    has saving: bool = False;

    async def load {
        loading = True;
        load_error = "";
        try {
            detail = await recipe_detail(id);
            options = await use_options();
        } except RemoteError as err {
            load_error = "Could not load this recipe: " + err.detail;
        }
        loading = False;
    }

    async can with [id] entry {
        detail = None;
        editing = False;
        use_error = "";
        pick = "";
        amount = "";
        await load();
    }

    async def add_use(e: any) {
        e.preventDefault();
        if pick == "" {
            use_error = "Pick an ingredient or a recipe to add.";
            return;
        }
        value = parseFloat(amount);
        if isNaN(value) or value <= 0 {
            use_error = "Enter a quantity of more than 0.";
            return;
        }
        parts = pick.split(":");
        adding = True;
        use_error = "";
        try {
            detail = await set_use(id, parts[0], parts[1], value);
            pick = "";
            amount = "";
        } except RemoteError as err {
            use_error = err.detail;
        }
        adding = False;
    }

    async def save_qty(line: UseLine, value: float) {
        use_error = "";
        try {
            detail = await set_use(id, line.kind, line.id, value);
        } except RemoteError as err {
            use_error = err.detail;
        }
    }

    async def drop_use(line: UseLine) {
        use_error = "";
        try {
            detail = await remove_use(id, line.kind, line.id);
        } except RemoteError as err {
            use_error = err.detail;
        }
    }

    def start_edit {
        if detail is not None {
            edit_name = detail.name;
            edit_servings = String(detail.servings);
            edit_steps = "\n".join(detail.steps);
            edit_error = "";
            editing = True;
        }
    }

    async def save_edit(e: any) {
        e.preventDefault();
        count = parseInt(edit_servings);
        if isNaN(count) or count < 1 {
            edit_error = "Servings must be a whole number of 1 or more.";
            return;
        }
        saving = True;
        edit_error = "";
        try {
            detail = await update_recipe(id, edit_name, count, edit_steps.split("\n"));
            editing = False;
        } except RemoteError as err {
            edit_error = err.detail;
        }
        saving = False;
    }

    async def drop_recipe {
        if detail is None {
            return;
        }
        if not window.confirm(
            f"Delete {detail.name}? It also comes off your week plan. This can't be undone."
        ) {
            return;
        }
        try {
            await delete_recipe(id);
            navigate("/recipes");
        } except RemoteError as err {
            load_error = err.detail;
        }
    }

    picked_unit = "";
    for o in options {
        if pick == o.kind + ":" + o.id {
            picked_unit = o.unit;
        }
    }

    if detail is None {
        return <section className="page">
            <Link to="/recipes" className="back">← Recipes</Link>
            {<Loading label="Loading recipe…" /> if loading else None}
            <Notice message={load_error} onRetry={load} />
        </section>;
    }
    d: RecipeDetail = detail;
    ingredient_opts = [o for o in options if o.kind == "ingredient"];
    recipe_opts = [o for o in options if o.kind == "recipe" and o.id != id];

    return <section className="page">
        <Link to="/recipes" className="back">← Recipes</Link>
        <Notice message={load_error} onRetry={load} />
        {<form className="card form" onSubmit={save_edit}>
            <h2>Edit recipe</h2>
            <div className="grid-2">
                <label className="field">
                    <span>Name</span>
                    <input
                        name="edit-name"
                        value={edit_name}
                        onInput={lambda (e: any) { edit_name = e.target.value; }}
                    />
                </label>
                <label className="field">
                    <span>Servings it makes</span>
                    <input
                        name="edit-servings"
                        type="number"
                        min="1"
                        step="1"
                        value={edit_servings}
                        onInput={lambda (e: any) { edit_servings = e.target.value; }}
                    />
                </label>
            </div>
            <label className="field">
                <span>Steps <em className="muted">(one per line)</em></span>
                <textarea
                    name="edit-steps"
                    rows={8}
                    value={edit_steps}
                    onInput={lambda (e: any) { edit_steps = e.target.value; }}
                />
            </label>
            <Notice message={edit_error} />
            <div className="actions">
                <button className="btn primary" type="submit" disabled={saving}>
                    {"Saving…" if saving else "Save"}
                </button>
                <button
                    className="btn ghost"
                    type="button"
                    onClick={lambda { editing = False; }}
                >Cancel</button>
            </div>
        </form>
            if editing
            else <div className="card">
                <div className="row between">
                    <div>
                        <h1>{d.name}</h1>
                        <p className="muted">Makes {d.servings} {"serving"
                                if d.servings == 1
                                else "servings"}</p>
                    </div>
                    <div className="actions">
                        <button className="btn" onClick={start_edit}>Edit</button>
                        <button className="btn ghost danger" onClick={drop_recipe}>Delete</button>
                    </div>
                </div>
                <div className="stats">
                    <div className="stat">
                        <span className="muted">Cost per serving</span>
                        <strong>{money(d.cost_per_serving)}</strong>
                    </div>
                    <div className="stat">
                        <span className="muted">Whole recipe</span>
                        <strong>{money(d.total_cost)}</strong>
                    </div>
                    <div className="stat">
                        <span className="muted">Contains</span>
                        <AllergenChips
                            items={[s.allergen for s in d.allergens]}
                            empty="No listed allergens"
                        />
                    </div>
                </div>
            </div>}
        <div className="card">
            <h2>What it uses</h2>
            {<p className="muted empty">Nothing yet. Add an ingredient or another recipe below.</p>
                if len(d.uses) == 0
                else None}
            {<div className="table-wrap">
                <table className="table">
                    <thead>
                        <tr>
                            <th>Item</th>
                            <th>Quantity</th>
                            <th className="num">Cost</th>
                            <th>Allergens</th>
                            <th />
                        </tr>
                    </thead>
                    <tbody>
                        {[
                            <UseRow
                                key={line.kind + line.id + String(line.qty)}
                                line={line}
                                onSave={save_qty}
                                onRemove={drop_use}
                            />
                            for line in d.uses
                        ]}
                    </tbody>
                    <tfoot>
                        <tr>
                            <td>Total</td>
                            <td />
                            <td className="num">{money(d.total_cost)}</td>
                            <td colSpan={2} />
                        </tr>
                    </tfoot>
                </table>
            </div>
                if len(d.uses) > 0
                else None}
            <form className="add-use" onSubmit={add_use}>
                <label className="field grow">
                    <span>Add an ingredient or a recipe</span>
                    <select
                        name="pick"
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
                                for o in ingredient_opts
                            ]}
                        </optgroup>
                        <optgroup label="Recipes (in servings)">
                            {[
                                <option key={o.id} value={"recipe:" + o.id}>{o.name}</option>
                                for o in recipe_opts
                            ]}
                        </optgroup>
                    </select>
                </label>
                <label className="field">
                    <span>Quantity{(" (" + picked_unit + ")") if picked_unit != "" else ""}</span>
                    <input
                        name="qty"
                        type="number"
                        min="0"
                        step="any"
                        value={amount}
                        onInput={lambda (e: any) { amount = e.target.value; }}
                    />
                </label>
                <div className="field">
                    <span>&nbsp;</span>
                    <button className="btn primary" type="submit" disabled={adding}>
                        {"Adding…" if adding else "Add"}
                    </button>
                </div>
            </form>
            <Notice message={use_error} />
            {<p className="muted">Your larder is empty. <Link
                    to="/larder"
                >Add ingredients</Link> first.</p>
                if len(ingredient_opts) == 0
                else None}
        </div>
        <div className="grid-2">
            <div className="card">
                <h2>Allergens</h2>
                {<p className="muted">None of the allergens Larder tracks, at any depth.</p>
                    if len(d.allergens) == 0
                    else None}
                <ul className="list allergen-list">
                    {[
                        <li key={s.allergen}>
                            <div className="stack tight">
                                <span className={"chip allergen-" + s.allergen}>{s.allergen}</span>
                                {<span className="path">From its own ingredients: {", ".join(
                                        s.ingredients
                                    )}</span>
                                    if len(s.ingredients) > 0
                                    else None}
                                {[
                                    <span key={v.id} className="path">
                                        Brought in by <Link to={"/recipe/" + v.id}>
                                            {v.name}
                                        </Link>: {v.path}</span>
                                    for v in s.recipes
                                ]}
                            </div>
                        </li>
                        for s in d.allergens
                    ]}
                </ul>
            </div>
            <div className="card">
                <h2>Used in</h2>
                {<p className="muted">No other recipe uses {d.name}.</p>
                    if len(d.used_in) == 0
                    else None}
                <ul className="list">
                    {[
                        <li key={u.id}>
                            <Link to={"/recipe/" + u.id}>{u.name}</Link>
                            <span className="badge">
                                {"directly" if u.direct else "through another recipe"}
                            </span>
                        </li>
                        for u in d.used_in
                    ]}
                </ul>
            </div>
        </div>
        <SwapPanel recipe_id={id} allergens={[s.allergen for s in d.allergens]} />
        <div className="card">
            <div className="row between">
                <h2>Steps</h2>
                {<button className="btn ghost small" onClick={start_edit}>Edit steps</button>
                    if not editing
                    else None}
            </div>
            {<p className="muted">No steps yet.</p> if len(d.steps) == 0 else None}
            <ol className="steps">{[<li key={i}>{s}</li> for (i, s) in enumerate(d.steps)]}</ol>
        </div>
    </section>;
}
