impl AllergenList(sources: list[AllergenSource]) -> JsxElement {
    if len(sources) == 0 {
        return <p className="muted">None of the six allergens, however deep you look.</p>;
    }
    return <ul className="list">
        {[
            <li
                key={s.allergen}
                style={{"alignItems": "flex-start", "flexDirection": "column", "gap": "0.3rem"}}
            >
                <div><span className="chip">{s.allergen}</span> <span className="small">
                        {"; ".join([
                            ("directly in this recipe" if v == "" else "through " + v)
                            for v in s.via
                        ])}
                    </span></div>
                <div className="path">{"; ".join(s.paths)}</div>
            </li>
            for s in sources
        ]}
    </ul>;
}

impl UsedInList(users: list[UsedInView]) -> JsxElement {
    if len(users) == 0 {
        return <p className="muted">No recipe uses this one yet.</p>;
    }
    return <ul className="list">
        {[
            <li key={u.id}>
                <Link to={"/recipe/" + u.id}>{u.name}</Link>
                <span className="muted small">
                    {"directly" if u.direct else "through " + u.through}
                </span>
            </li>
            for u in users
        ]}
    </ul>;
}

impl page(id: str) -> JsxPage {
    has d: RecipeDetail | None = None;
    has loading: bool = True;
    has load_error: str = "";
    has larder: list[IngredientView] = [];
    has others: list[RecipeSummary] = [];
    has editing: bool = False;
    has e_name: str = "";
    has e_servings: str = "";
    has e_steps: str = "";
    has edit_error: str = "";
    has pick: str = "";
    has amount: str = "";
    has use_error: str = "";
    has busy: bool = False;
    has qty_for: str = "";
    has qty: str = "";
    has swap_for: str = "";
    has swapping: bool = False;
    has swap_error: str = "";
    has swaps: list[Suggestion] = [];
    has swaps_shown: str = "";

    async def suggest {
        if swap_for == "" {
            swap_error = "Pick an allergen first.";
            return;
        }
        swapping = True;
        swap_error = "";
        swaps = [];
        try {
            got: SuggestionResult = await substitutes(id, swap_for);
            if got.ok {
                swaps = got.suggestions;
                swaps_shown = swap_for;
            } else {
                swap_error = got.error;
            }
        } except RemoteError as failure {
            swap_error = "Couldn't reach Larder: " + failure.detail;
        }
        swapping = False;
    }

    async def load {
        loading = True;
        load_error = "";
        try {
            d = await recipe_detail(id);
            larder = await ingredients();
            others = await recipes();
        } except RemoteError as failure {
            load_error = "Couldn't load this recipe: " + failure.detail;
        }
        loading = False;
    }

    async can with [id] entry {
        editing = False;
        pick = "";
        amount = "";
        use_error = "";
        await load();
    }

    def start_edit {
        if d is None {
            return;
        }
        e_name = d.name;
        e_servings = str(d.servings);
        e_steps = "\n".join(d.steps);
        edit_error = "";
        editing = True;
    }

    async def save_edit(e: any) {
        e.preventDefault();
        count = parseInt(e_servings);
        if isNaN(count) or count < 1 {
            edit_error = "Servings must be a whole number, 1 or more.";
            return;
        }
        busy = True;
        try {
            r: Outcome = await save_recipe(id, e_name, count, e_steps.split("\n"));
            if r.ok {
                editing = False;
                await load();
            } else {
                edit_error = r.error;
            }
        } except RemoteError as failure {
            edit_error = "Couldn't save: " + failure.detail;
        }
        busy = False;
    }

    async def drop_recipe {
        if d is None or not window.confirm(f"Delete {d.name}? This can't be undone.") {
            return;
        }
        try {
            r: Outcome = await delete_recipe(id);
            if r.ok {
                navigate("/recipes");
            } else {
                load_error = r.error;
            }
        } except RemoteError as failure {
            load_error = "Couldn't delete it: " + failure.detail;
        }
    }

    async def add(e: any) {
        e.preventDefault();
        value = parseFloat(amount);
        if pick == "" {
            use_error = "Pick an ingredient or a recipe.";
            return;
        }
        if isNaN(value) or value <= 0 {
            use_error = "Enter a quantity more than zero.";
            return;
        }
        busy = True;
        use_error = "";
        try {
            r: Outcome = await add_use(id, pick, value);
            if r.ok {
                pick = "";
                amount = "";
                await load();
            } else {
                use_error = r.error;
            }
        } except RemoteError as failure {
            use_error = "Couldn't add it: " + failure.detail;
        }
        busy = False;
    }

    async def save_qty(use_id: str) {
        value = parseFloat(qty);
        if isNaN(value) or value <= 0 {
            use_error = "Enter a quantity more than zero.";
            return;
        }
        try {
            r: Outcome = await change_use(id, use_id, value);
            if r.ok {
                qty_for = "";
                use_error = "";
                await load();
            } else {
                use_error = r.error;
            }
        } except RemoteError as failure {
            use_error = "Couldn't change it: " + failure.detail;
        }
    }

    async def drop_use(use_id: str) {
        try {
            r: Outcome = await remove_use(id, use_id);
            if r.ok {
                await load();
            } else {
                use_error = r.error;
            }
        } except RemoteError as failure {
            use_error = "Couldn't remove it: " + failure.detail;
        }
    }

    if loading and d is None {
        return <Loading label="Loading the recipe…" />;
    }
    if d is None {
        if load_error != "" {
            return <ErrorNote message={load_error} onRetry={load} />;
        }
        return <div className="empty">This recipe isn't in your collection. <Link
                to="/recipes"
            >Back to recipes</Link></div>;
    }

    used_ids = [u.target for u in d.uses];
    pick_unit = "";
    for i in larder {
        if i.id == pick {
            pick_unit = i.unit;
        }
    }
    for r in others {
        if r.id == pick {
            pick_unit = "servings";
        }
    }

    return <>
        <div className="no-print" style={{"marginBottom": "0.5rem"}}>
            <Link to="/recipes">← All recipes</Link>
        </div>
        {<section className="card" style={{"marginBottom": "1rem"}}>
            <h2 style={{"marginBottom": "0.85rem"}}>Edit recipe</h2>
            <form className="form" onSubmit={save_edit}>
                <div className="field-row">
                    <label>Name<input
                            value={e_name}
                            onInput={lambda (e: any) { e_name = e.target.value; }}
                        /></label>
                    <label>Servings it makes<input
                            type="number"
                            min="1"
                            step="1"
                            value={e_servings}
                            onInput={lambda (e: any) { e_servings = e.target.value; }}
                        /></label>
                </div>
                <label>
                    <span>Steps <span className="muted small">(one per line)</span></span>
                    <textarea
                        value={e_steps}
                        onInput={lambda (e: any) { e_steps = e.target.value; }}
                    ></textarea>
                </label>
                <ErrorNote message={edit_error} />
                <div className="actions">
                    <button className="primary" type="submit" disabled={busy}>
                        {"Saving…" if busy else "Save"}
                    </button>
                    <button type="button" onClick={lambda { editing = False; }}>Cancel</button>
                </div>
            </form>
        </section>
            if editing
            else <div className="page-head">
                <div>
                    <h1>{d.name}</h1>
                    <p>Makes {d.servings} {"serving" if d.servings == 1 else "servings"}</p>
                </div>
                <div className="actions no-print">
                    <button onClick={start_edit}>Edit</button>
                    <button className="danger" onClick={drop_recipe}>Delete</button>
                </div>
            </div>}
        <ErrorNote message={load_error} onRetry={load} />
        <div className="card" style={{"marginBottom": "1rem"}}>
            <div className="stat-row">
                <div className="stat">
                    <div className="label">Cost per serving</div>
                    <div className="value">{money(d.cost_per_serving)}</div>
                </div>
                <div className="stat">
                    <div className="label">Whole recipe</div>
                    <div className="value">{money(d.total_cost)}</div>
                </div>
                <div className="stat">
                    <div className="label">Allergens</div>
                    <div className="value" style={{"fontSize": "1rem", "paddingTop": "0.3rem"}}>
                        <AllergenChips
                            allergens={[s.allergen for s in d.allergens]}
                            none_label="none"
                        />
                    </div>
                </div>
            </div>
        </div>
        <div className="grid-2">
            <div className="stack">
                <section className="card" aria-labelledby="uses">
                    <div className="card-head"><h2 id="uses">What it uses</h2></div>
                    {<div
                        className="empty"
                    >It uses nothing yet. Add ingredients or other recipes below.</div>
                        if len(d.uses) == 0
                        else <div className="table-wrap">
                            <table className="table">
                                <thead>
                                    <tr>
                                        <th>Item</th>
                                        <th className="num">Quantity</th>
                                        <th className="num">Cost</th>
                                        <th><span className="sr-only">Actions</span></th>
                                    </tr>
                                </thead>
                                <tbody>
                                    {[
                                        <tr key={u.id}>
                                            <td>
                                                <div className="kind">{u.kind}</div>
                                                {<Link to={"/recipe/" + u.target}>
                                                    <strong>{u.name}</strong>
                                                </Link>
                                                    if u.kind == "recipe"
                                                    else <strong>{u.name}</strong>}
                                                {<div style={{"marginTop": "0.2rem"}}>
                                                    <AllergenChips allergens={u.allergens} />
                                                </div>
                                                    if len(u.allergens) > 0
                                                    else None}
                                            </td>
                                            <td className="num">
                                                {<span
                                                    className="actions"
                                                    style={{"justifyContent": "flex-end", "flexWrap": "nowrap"}}
                                                >
                                                    <input
                                                        aria-label={"Quantity of " + u.name}
                                                        inputMode="decimal"
                                                        style={{"width": "5.5rem"}}
                                                        value={qty}
                                                        onInput={lambda (e: any) { qty = e.target.value; }}
                                                    />
                                                    <button
                                                        className="small primary"
                                                        onClick={lambda { save_qty(u.id) }}
                                                    >Save</button>
                                                </span>
                                                    if qty_for == u.id
                                                    else <span>{quantity(u.quantity)} <span
                                                            className="muted small"
                                                        >{u.unit}</span></span>}
                                            </td>
                                            <td className="num">{money(u.cost)}</td>
                                            <td className="row-actions no-print">
                                                {<button
                                                    className="ghost small"
                                                    onClick={lambda { qty_for = ""; }}
                                                >Cancel</button>
                                                    if qty_for == u.id
                                                    else <button
                                                        className="ghost small"
                                                        onClick={lambda {
                                                            qty_for = u.id;
                                                            qty = quantity(u.quantity);
                                                        }}
                                                    >Change</button>}
                                                <button
                                                    className="ghost small danger"
                                                    onClick={lambda { drop_use(u.id) }}
                                                >Remove</button>
                                            </td>
                                        </tr>
                                        for u in d.uses
                                    ]}
                                    <tr className="total-row">
                                        <td>Total</td>
                                        <td></td>
                                        <td className="num">{money(d.total_cost)}</td>
                                        <td></td>
                                    </tr>
                                </tbody>
                            </table>
                        </div>}
                    <form className="form no-print" onSubmit={add} style={{"marginTop": "1rem"}}>
                        <div className="field-row">
                            <label>Add
                                <select
                                    value={pick}
                                    onChange={lambda (e: any) {
                                        pick = e.target.value;
                                        use_error = "";
                                    }}
                                >
                                    <option value="">Choose…</option>
                                    <optgroup label="Ingredients">
                                        {[
                                            <option
                                                key={i.id}
                                                value={i.id}
                                                disabled={i.id in used_ids}
                                            >{i.name} ({i.unit})</option>
                                            for i in larder
                                        ]}
                                    </optgroup>
                                    <optgroup label="Recipes">
                                        {[
                                            <option
                                                key={r.id}
                                                value={r.id}
                                                disabled={r.id in used_ids}
                                            >{r.name}</option>
                                            for r in others
                                        ]}
                                    </optgroup>
                                </select></label>
                            <label>
                                {"Quantity" if pick_unit == "" else "Quantity (" + pick_unit + ")"}
                                <input
                                    inputMode="decimal"
                                    value={amount}
                                    placeholder={"servings of it" if pick_unit == "servings" else "in its unit"}
                                    onInput={lambda (e: any) { amount = e.target.value; }}
                                />
                            </label>
                        </div>
                        <ErrorNote message={use_error} />
                        <div className="actions">
                            <button
                                className="primary"
                                type="submit"
                                disabled={busy}
                            >Add to recipe</button>
                            {<span className="muted small">Your larder is empty: <Link
                                    to="/larder"
                                >add ingredients</Link>.</span>
                                if len(larder) == 0
                                else None}
                        </div>
                    </form>
                </section>
                <section className="card" aria-labelledby="steps">
                    <h2 id="steps" style={{"marginBottom": "0.6rem"}}>Steps</h2>
                    {<p className="muted">No steps written yet.</p>
                        if len(d.steps) == 0
                        else <ol className="steps">
                            {[<li key={str(n)}>{s}</li> for (n, s) in enumerate(d.steps)]}
                        </ol>}
                </section>
            </div>
            <div className="stack">
                <section className="card" aria-labelledby="allergens">
                    <h2 id="allergens" style={{"marginBottom": "0.6rem"}}>Allergens</h2>
                    <AllergenList sources={d.allergens} />
                </section>
                <section className="card" aria-labelledby="usedin">
                    <h2 id="usedin" style={{"marginBottom": "0.6rem"}}>Used in</h2>
                    <UsedInList users={d.used_in} />
                </section>
                {<section className="card no-print" aria-labelledby="swaphead">
                    <h2 id="swaphead" style={{"marginBottom": "0.3rem"}}>Substitutes</h2>
                    <p
                        className="muted small"
                        style={{"marginBottom": "0.75rem"}}
                    >Ask the AI what to use instead of the ingredients that bring an allergen in.</p>
                    <div className="actions" style={{"flexWrap": "nowrap"}}>
                        <select
                            aria-label="Allergen to avoid"
                            value={swap_for}
                            disabled={swapping}
                            onChange={lambda (e: any) {
                                swap_for = e.target.value;
                                swap_error = "";
                            }}
                        >
                            <option value="">Allergen to avoid…</option>
                            {[
                                <option key={s.allergen} value={s.allergen}>{s.allergen}</option>
                                for s in d.allergens
                            ]}
                        </select>
                        <button
                            className="primary"
                            style={{"whiteSpace": "nowrap"}}
                            disabled={swapping or swap_for == ""}
                            onClick={suggest}
                        >{"Asking…" if swapping else "Suggest"}</button>
                    </div>
                    {<Loading label={"Finding " + swap_for + "-free substitutes…"} />
                        if swapping
                        else None}
                    <div style={{"marginTop": "0.75rem"}}>
                        <ErrorNote
                            message={swap_error}
                            onRetry={suggest if swap_for != "" else None}
                        />
                    </div>
                    {<div>
                        <div
                            className="kind"
                            style={{"marginBottom": "0.5rem"}}
                        >Without {swaps_shown}</div>
                        {[
                            <div key={str(n)} className="suggestion">
                                <div><span className="muted small">Instead of</span> <strong>
                                        {w.replaces}
                                    </strong></div>
                                <div>use <strong>{w.substitute}</strong></div>
                                <div className="muted small">{w.reason}</div>
                            </div>
                            for (n, w) in enumerate(swaps)
                        ]}
                    </div>
                        if len(swaps) > 0 and not swapping
                        else None}
                </section>
                    if len(d.allergens) > 0
                    else None}
            </div>
        </div>
    </>;
}
