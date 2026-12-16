impl UseRow(use: UseInfo, onSave: any, onRemove: any) -> JsxElement {
    has draft: str = qty(use.quantity);
    has busy: bool = False;

    async def save {
        busy = True;
        await onSave(use, draft);
        busy = False;
    }

    changed = draft.strip() != qty(use.quantity);

    return <tr>
        <td>
            {<Link to={"/recipe/" + use.id}><strong>{use.name}</strong></Link>
                if use.kind == "recipe"
                else <strong>{use.name}</strong>}
            <div className="muted small-text">
                {"recipe" if use.kind == "recipe" else "ingredient"}
            </div>
        </td>
        <td className="num">
            <div className="row end" style={{"flexWrap": "nowrap"}}>
                <input
                    aria-label={"Quantity of " + use.name}
                    style={{"width": "5.5rem", "textAlign": "right"}}
                    inputMode="decimal"
                    value={draft}
                    onInput={lambda (e: any) { draft = e.target.value; }}
                />
                <span
                    className="muted small-text"
                    style={{"minWidth": "3.6rem", "textAlign": "left"}}
                >{use.unit}</span>
            </div>
        </td>
        <td className="num">{money(use.cost)}</td>
        <td><AllergenChips allergens={use.allergens} none="—" /></td>
        <td className="num">
            <div className="row end" style={{"flexWrap": "nowrap"}}>
                {<button className="small primary" disabled={busy} onClick={save}>Save</button>
                    if changed
                    else None}
                <button
                    className="small danger"
                    onClick={lambda -> any { onRemove(use) }}
                >Remove</button>
            </div>
        </td>
    </tr>;
}

impl page(id: str) -> JsxPage {
    has recipe: RecipeDetail | None = None;
    has loading: bool = True;
    has error: str = "";
    has use_error: str = "";
    has pick: str = "";
    has amount: str = "";
    has adding: bool = False;
    has editing: bool = False;
    has edit_name: str = "";
    has edit_servings: str = "";
    has edit_steps: str = "";
    has edit_error: str = "";
    has swap_for: str = "";
    has swaps: list[Suggestion] = [];
    has swaps_loading: bool = False;
    has swaps_error: str = "";
    has swaps_asked: str = "";

    async def load {
        loading = True;
        error = "";
        try {
            recipe = await get_recipe(id);
        } except RemoteError as e {
            error = problem(e);
        }
        loading = False;
    }

    async can with [id] entry {
        editing = False;
        swaps = [];
        swaps_error = "";
        swaps_asked = "";
        swap_for = "";
        use_error = "";
        pick = "";
        amount = "";
        await load();
    }

    async def ask_swaps {
        allergen = swap_for;
        if allergen == "" and recipe is not None and len(recipe.allergens) > 0 {
            allergen = recipe.allergens[0].allergen;
        }
        if allergen == "" {
            return;
        }
        swaps_error = "";
        swaps = [];
        swaps_asked = allergen;
        swaps_loading = True;
        try {
            swaps = await suggest_substitutes(id, allergen);
        } except RemoteError as e {
            swaps_error = problem(e);
        }
        swaps_loading = False;
    }

    async def add_use(e: any) {
        e.preventDefault();
        use_error = "";
        if pick == "" {
            use_error = "Choose an ingredient or a recipe to use.";
            return;
        }
        q = 0.0;
        try {
            q = float(amount.strip());
        } except Exception {
            use_error = "The quantity must be a number.";
            return;
        }
        parts = pick.split("|");
        adding = True;
        try {
            recipe = await set_use(id, parts[0], parts[1], q);
            pick = "";
            amount = "";
        } except RemoteError as err {
            use_error = problem(err);
        }
        adding = False;
    }

    async def save_use(use: UseInfo, draft: str) {
        use_error = "";
        q = 0.0;
        try {
            q = float(draft.strip());
        } except Exception {
            use_error = "The quantity must be a number.";
            return;
        }
        try {
            recipe = await set_use(id, use.kind, use.id, q);
        } except RemoteError as err {
            use_error = problem(err);
        }
    }

    async def drop_use(use: UseInfo) {
        use_error = "";
        try {
            recipe = await remove_use(id, use.kind, use.id);
        } except RemoteError as err {
            use_error = problem(err);
        }
    }

    def start_edit {
        if recipe is not None {
            edit_name = recipe.name;
            edit_servings = str(recipe.servings);
            edit_steps = "\n".join(recipe.steps);
            edit_error = "";
            editing = True;
        }
    }

    async def save_edit(e: any) {
        e.preventDefault();
        edit_error = "";
        count = 0;
        try {
            count = int(edit_servings.strip());
        } except Exception {
            edit_error = "Servings must be a whole number.";
            return;
        }
        try {
            recipe = await update_recipe(id, edit_name, count, edit_steps.split("\n"));
            editing = False;
        } except RemoteError as err {
            edit_error = problem(err);
        }
    }

    async def drop_recipe {
        if recipe is None or not window.confirm(f"Delete the recipe {recipe.name}?") {
            return;
        }
        try {
            await delete_recipe(id);
            navigate("/recipes");
        } except RemoteError as err {
            use_error = problem(err);
        }
    }

    chosen = [c for c in (recipe.choices if recipe else []) if c.kind + "|" + c.id == pick];
    pick_unit = chosen[0].unit if len(chosen) > 0 else "";

    if loading and recipe is None {
        return <Loading />;
    }
    if recipe is None {
        return <div>
            <ErrorBox message={error or "That recipe could not be found."} onRetry={load} />
            <p><Link to="/recipes">← All recipes</Link></p>
        </div>;
    }
    r = recipe;
    return <div>
        <p className="small-text" style={{"margin": "0 0 0.5rem"}}>
            <Link to="/recipes">← All recipes</Link>
        </p>
        {<div className="card">
            <h2>Edit recipe</h2>
            <form className="stack" onSubmit={save_edit}>
                <div className="row">
                    <label className="field" style={{"flex": "3"}}>Name
                            <input
                            name="edit-name"
                            value={edit_name}
                            onInput={lambda (e: any) { edit_name = e.target.value; }}
                        /></label>
                    <label className="field">Servings
                            <input
                            name="edit-servings"
                            inputMode="numeric"
                            value={edit_servings}
                            onInput={lambda (e: any) { edit_servings = e.target.value; }}
                        /></label>
                </div>
                <label className="field">Steps, one per line
                        <textarea
                        name="edit-steps"
                        rows={6}
                        value={edit_steps}
                        onInput={lambda (e: any) { edit_steps = e.target.value; }}
                    /></label>
                {<ErrorBox message={edit_error} /> if edit_error != "" else None}
                <div className="row end">
                    <button type="button" onClick={lambda { editing = False; }}>Cancel</button>
                    <button className="primary" type="submit">Save</button>
                </div>
            </form>
        </div>
            if editing
            else <div className="page-head">
                <div>
                    <h1>{r.name}</h1>
                    <p className="sub">Serves {r.servings} · {money(
                            r.cost_per_serving
                        )} per serving · {money(r.cost_total)} in all</p>
                </div>
                <div className="row">
                    <button onClick={start_edit}>Edit</button>
                    <button className="danger" onClick={drop_recipe}>Delete</button>
                </div>
            </div>}
        <div className="grid-side">
            <div>
                <div className="card">
                    <h2>Uses</h2>
                    {<ErrorBox message={use_error} /> if use_error != "" else None}
                    {<p
                        className="empty"
                    >This recipe uses nothing yet. Add an ingredient or another recipe below.</p>
                        if len(r.uses) == 0
                        else <div className="table-wrap">
                            <table>
                                <thead>
                                    <tr>
                                        <th>Item</th>
                                        <th className="num">Quantity</th>
                                        <th className="num">Cost</th>
                                        <th>Allergens</th>
                                        <th></th>
                                    </tr>
                                </thead>
                                <tbody>
                                    {[
                                        <UseRow
                                            key={u.kind + u.id + qty(u.quantity)}
                                            use={u}
                                            onSave={save_use}
                                            onRemove={drop_use}
                                        />
                                        for u in r.uses
                                    ]}
                                </tbody>
                            </table>
                        </div>}
                    <form
                        className="row"
                        style={{"marginTop": "0.9rem", "alignItems": "flex-end"}}
                        onSubmit={add_use}
                    >
                        <label
                            className="field"
                            style={{"flex": "3", "minWidth": "12rem"}}
                        >Add an ingredient or recipe
                            <select
                                name="pick"
                                value={pick}
                                onChange={lambda (e: any) { pick = e.target.value; }}
                            >
                                <option value="">Choose…</option>
                                <optgroup label="Ingredients">
                                    {[
                                        <option
                                            key={c.id}
                                            value={c.kind + "|" + c.id}
                                        >{c.name} ({c.unit})</option>
                                        for c in r.choices
                                        if c.kind == "ingredient"
                                    ]}
                                </optgroup>
                                <optgroup label="Recipes (in servings)">
                                    {[
                                        <option key={c.id} value={c.kind + "|" + c.id}>
                                            {c.name}
                                        </option>
                                        for c in r.choices
                                        if c.kind == "recipe"
                                    ]}
                                </optgroup>
                            </select></label>
                        <label className="field">Quantity{(" (" + pick_unit + ")")
                                if pick_unit != ""
                                else ""}<input
                                name="amount"
                                inputMode="decimal"
                                value={amount}
                                placeholder="0"
                                onInput={lambda (e: any) { amount = e.target.value; }}
                            /></label>
                        <button className="primary" type="submit" disabled={adding}>
                            {"Adding…" if adding else "Add"}
                        </button>
                    </form>
                    {<p className="muted small-text">Your larder is empty. <Link
                            to="/larder"
                        >Add ingredients</Link> first.</p>
                        if len(r.choices) == 0
                        else None}
                </div>
                <div className="card">
                    <h2>Steps</h2>
                    {<p className="muted">No steps yet.</p>
                        if len(r.steps) == 0
                        else <ol className="steps">
                            {[<li key={str(n)}>{s}</li> for (n, s) in enumerate(r.steps)]}
                        </ol>}
                </div>
            </div>
            <div>
                <div className="card">
                    <h2>Cost</h2>
                    <div className="row" style={{"gap": "2rem"}}>
                        <div>
                            <div className="stat">{money(r.cost_per_serving)}</div>
                            <div className="stat-label">per serving</div>
                        </div>
                        <div>
                            <div className="stat">{money(r.cost_total)}</div>
                            <div className="stat-label">for {r.servings} servings</div>
                        </div>
                    </div>
                </div>
                <div className="card">
                    <h2>Allergens</h2>
                    {<p className="muted">No allergens, at any depth.</p>
                        if len(r.allergens) == 0
                        else <ul className="list">
                            {[
                                <li key={a.allergen}>
                                    <span className="chip allergen">{a.allergen}</span>
                                    {<div
                                        className="small-text"
                                        style={{"marginTop": "0.3rem"}}
                                    >Directly from: {", ".join(a.direct)}</div>
                                        if len(a.direct) > 0
                                        else None}
                                    {[
                                        <div
                                            key={v.id}
                                            className="small-text"
                                            style={{"marginTop": "0.3rem"}}
                                        >
                                        Through <Link to={"/recipe/" + v.id}>{v.name}</Link><div
                                                className="muted"
                                            >{"; ".join(v.chains)}</div></div>
                                        for v in a.via
                                    ]}
                                </li>
                                for a in r.allergens
                            ]}
                        </ul>}
                </div>
                <div className="card">
                    <h2>✨ Allergen substitutes</h2>
                    {<p className="muted">Nothing to swap: this recipe has no allergens.</p>
                        if len(r.allergens) == 0
                        else <div className="stack">
                            <p
                                className="muted small-text"
                                style={{"margin": 0}}
                            >Pick an allergen and AI suggests swaps for the ingredients that bring it in, at any depth.</p>
                            <div className="row">
                                <select
                                    name="swap-allergen"
                                    aria-label="Allergen to remove"
                                    style={{"flex": "1", "width": "auto"}}
                                    value={swap_for or r.allergens[0].allergen}
                                    disabled={swaps_loading}
                                    onChange={lambda (e: any) { swap_for = e.target.value; }}
                                >
                                    {[
                                        <option key={a.allergen} value={a.allergen}>
                                            {a.allergen}
                                        </option>
                                        for a in r.allergens
                                    ]}
                                </select>
                                <button
                                    className="primary"
                                    onClick={ask_swaps}
                                    disabled={swaps_loading}
                                >{"Asking…" if swaps_loading else "Suggest substitutes"}</button>
                            </div>
                            {<Loading text={"AI is finding substitutes for " + swaps_asked + "…"} />
                                if swaps_loading
                                else None}
                            {<ErrorBox message={swaps_error} onRetry={ask_swaps} />
                                if swaps_error != "" and not swaps_loading
                                else None}
                            {<div>
                                <p
                                    className="small-text muted"
                                    style={{"margin": "0 0 0.5rem"}}
                                >Without {swaps_asked}:</p>
                                {[
                                    <div key={str(n)} className="suggestion">
                                        <div><strong>{s.ingredient}</strong> → <strong>
                                                {s.substitute}
                                            </strong></div>
                                        {<div className="muted small-text">in {s.found_in}</div>
                                            if s.found_in != ""
                                            else None}
                                        <div className="small-text">{s.reason}</div>
                                    </div>
                                    for (n, s) in enumerate(swaps)
                                ]}
                            </div>
                                if len(swaps) > 0 and not swaps_loading
                                else None}
                        </div>}
                </div>
                <div className="card">
                    <h2>Used in</h2>
                    {<p className="muted">No other recipe uses this one.</p>
                        if len(r.used_in) == 0
                        else <ul className="list">
                            {[
                                <li key={u.id}>
                                    <Link to={"/recipe/" + u.id}>{u.name}</Link>
                                    <span className="muted small-text"> · {"directly"
                                            if u.depth == 1
                                            else u.chain}</span>
                                </li>
                                for u in r.used_in
                            ]}
                        </ul>}
                </div>
            </div>
        </div>
    </div>;
}
