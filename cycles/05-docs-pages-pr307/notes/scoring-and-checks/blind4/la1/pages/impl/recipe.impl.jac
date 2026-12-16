impl UseRow(use: UseView, onSave: any, onRemove: any) -> JsxElement {
    has draft: str = qty_text(use.qty);
    has busy: bool = False;

    async def save(e: any) {
        e.preventDefault();
        busy = True;
        await onSave(use, draft);
        busy = False;
    }

    changed = draft.strip() != qty_text(use.qty);
    return <tr>
        <td>
            {<Link to={"/recipe/" + use.id}><strong>{use.name}</strong></Link>
                if use.kind == "recipe"
                else <strong>{use.name}</strong>}
            {<span className="chip recipe" style={{"marginLeft": "0.4rem"}}>recipe</span>
                if use.kind == "recipe"
                else None}
            <div><Chips items={use.allergens} /></div>
        </td>
        <td>
            <form className="meal-ctl" onSubmit={save}>
                <input
                    aria-label={"Quantity of " + use.name}
                    value={draft}
                    inputMode="decimal"
                    onInput={lambda (e: any) { draft = e.target.value; }}
                />
                <span className="muted">{use.unit}</span>
                {<button className="btn small" type="submit" disabled={busy}>Save</button>
                    if changed
                    else None}
            </form>
        </td>
        <td className="num">{money(use.cost)}</td>
        <td className="num">
            <button
                className="btn small danger"
                type="button"
                aria-label={"Remove " + use.name}
                onClick={lambda { onRemove(use) }}
            >Remove</button>
        </td>
    </tr>;
}

impl page(id: str) -> JsxPage {
    has detail: RecipeDetail | None = None;
    has loading: bool = True;
    has problem: str = "";
    has missing: bool = False;
    has ingredients: list[IngredientView] = [];
    has recipes: list[RecipeSummary] = [];
    has kind: str = "ingredient";
    has target: str = "";
    has qty: str = "";
    has adding: bool = False;
    has useProblem: str = "";
    has editing: bool = False;
    has name: str = "";
    has servings: str = "";
    has steps: str = "";
    has saving: bool = False;
    has editProblem: str = "";

    async def load {
        problem = "";
        try {
            got: RecipeDetail | None = await get_recipe(id);
            detail = got;
            missing = got is None;
            ingredients = await list_ingredients();
            recipes = await list_recipes();
        } except RemoteError as err {
            problem = f"Couldn't load this recipe: {err.detail}";
        }
        loading = False;
    }

    async can with [id] entry {
        loading = True;
        editing = False;
        useProblem = "";
        await load();
    }

    async def add_use(e: any) {
        e.preventDefault();
        useProblem = "";
        if target == "" {
            useProblem = "Pick what the recipe uses.";
            return;
        }
        amount = 0.0;
        try {
            amount = float(qty.strip());
        } except ValueError {
            useProblem = "The quantity must be a number.";
            return;
        }
        adding = True;
        try {
            done: Outcome = await set_use(id, kind, target, amount);
            if done.ok {
                target = "";
                qty = "";
                await load();
            } else {
                useProblem = done.error;
            }
        } except RemoteError as err {
            useProblem = f"Couldn't add it: {err.detail}";
        }
        adding = False;
    }

    async def save_qty(use: UseView, text: str) {
        useProblem = "";
        amount = 0.0;
        try {
            amount = float(text.strip());
        } except ValueError {
            useProblem = f"The quantity of {use.name} must be a number.";
            return;
        }
        try {
            done: Outcome = await set_use(id, use.kind, use.id, amount);
            if done.ok {
                await load();
            } else {
                useProblem = done.error;
            }
        } except RemoteError as err {
            useProblem = f"Couldn't change it: {err.detail}";
        }
    }

    async def drop_use(use: UseView) {
        useProblem = "";
        try {
            await remove_use(id, use.kind, use.id);
            await load();
        } except RemoteError as err {
            useProblem = f"Couldn't remove it: {err.detail}";
        }
    }

    def start_edit {
        if detail is not None {
            name = detail.name;
            servings = str(detail.servings);
            steps = "\n".join(detail.steps);
            editProblem = "";
            editing = True;
        }
    }

    async def save_edit(e: any) {
        e.preventDefault();
        editProblem = "";
        count = 0;
        try {
            count = int(servings.strip());
        } except ValueError {
            editProblem = "Servings must be a whole number.";
            return;
        }
        saving = True;
        try {
            done: Outcome = await save_recipe(id, name, count, steps.split("\n"));
            if done.ok {
                editing = False;
                await load();
            } else {
                editProblem = done.error;
            }
        } except RemoteError as err {
            editProblem = f"Couldn't save: {err.detail}";
        }
        saving = False;
    }

    async def drop_recipe {
        if detail is None or not window.confirm(f"Delete {detail.name}?") {
            return;
        }
        try {
            done: Outcome = await delete_recipe(id);
            if done.ok {
                navigate("/");
            } else {
                problem = done.error;
            }
        } except RemoteError as err {
            problem = f"Couldn't delete it: {err.detail}";
        }
    }

    def pick_kind(k: str) {
        kind = k;
        target = "";
    }

    if loading {
        return <section className="page"><Loading text="Loading recipe…" /></section>;
    }
    if missing {
        return <section className="page">
            <h1>Recipe not found</h1>
            <p className="muted">It isn't in your collection. <Link
                    to="/"
                >Back to your recipes</Link>.</p>
        </section>;
    }
    if detail is None {
        return <section className="page"><Problem message={problem} onRetry={load} /></section>;
    }
    d: RecipeDetail = detail;
    unit_label = "servings";
    if kind == "ingredient" {
        for i in ingredients {
            if i.id == target {
                unit_label = i.unit;
            }
        }
    }
    options = (
        [<option key={i.id} value={i.id}>{i.name} ({i.unit})</option> for i in ingredients]
            if kind == "ingredient"
            else [
                <option key={r.id} value={r.id}>{r.name} (makes {r.servings})</option>
                for r in recipes
                if r.id != id
            ]
    );
    return <section className="page">
        <div className="head-row">
            <div className="page-head">
                <p className="muted"><Link to="/">Recipes</Link> /</p>
                <h1>{d.name}</h1>
                <p className="muted">Makes {d.servings} serving{"" if d.servings == 1 else "s"}</p>
            </div>
            <div className="actions">
                <button className="btn" type="button" onClick={start_edit}>Edit</button>
                <button className="btn danger" type="button" onClick={drop_recipe}>Delete</button>
            </div>
        </div>
        <Problem message={problem} onRetry={load} />
        {<form className="card stack" onSubmit={save_edit}>
            <h2>Edit recipe</h2>
            <div className="row2">
                <label className="field">
                    <span>Name</span>
                    <input value={name} onInput={lambda (e: any) { name = e.target.value; }} />
                </label>
                <label className="field">
                    <span>Servings it makes</span>
                    <input
                        value={servings}
                        inputMode="numeric"
                        onInput={lambda (e: any) { servings = e.target.value; }}
                    />
                </label>
            </div>
            <label className="field">
                <span>Steps, one per line</span>
                <textarea
                    rows={6}
                    value={steps}
                    onInput={lambda (e: any) { steps = e.target.value; }}
                />
            </label>
            <Problem message={editProblem} />
            <div className="actions">
                <button className="btn primary" type="submit" disabled={saving}>
                    {"Saving…" if saving else "Save"}
                </button>
                <button
                    className="btn"
                    type="button"
                    onClick={lambda { editing = False; }}
                >Cancel</button>
            </div>
        </form>
            if editing
            else None}
        <div className="stats">
            <div className="stat">
                <div className="label">Cost per serving</div>
                <div className="value">{money(d.cost_per_serving)}</div>
            </div>
            <div className="stat">
                <div className="label">Whole recipe</div>
                <div className="value">{money(d.batch_cost)}</div>
            </div>
            <div className="stat">
                <div className="label">Allergens</div>
                <div className="value">{len(d.allergens)}</div>
            </div>
            <div className="stat">
                <div className="label">Used in</div>
                <div className="value">{len(d.used_in)}</div>
            </div>
        </div>
        <div className="cols">
            <div className="stack">
                <div className="card">
                    <h2>Uses</h2>
                    {<p
                        className="empty"
                    >Nothing yet. Add an ingredient or another recipe below.</p>
                        if len(d.uses) == 0
                        else <div className="table-wrap">
                            <table>
                                <thead>
                                    <tr>
                                        <th>Item</th>
                                        <th>Quantity</th>
                                        <th className="num">Cost</th>
                                        <th></th>
                                    </tr>
                                </thead>
                                <tbody>
                                    {[
                                        <UseRow
                                            key={u.kind + u.id + str(u.qty)}
                                            use={u}
                                            onSave={save_qty}
                                            onRemove={drop_use}
                                        />
                                        for u in d.uses
                                    ]}
                                </tbody>
                                <tfoot>
                                    <tr>
                                        <td colSpan={2}>Whole recipe</td>
                                        <td className="num">{money(d.batch_cost)}</td>
                                        <td></td>
                                    </tr>
                                </tfoot>
                            </table>
                        </div>}
                    <form className="stack" style={{"marginTop": "1rem"}} onSubmit={add_use}>
                        <h3>Add to this recipe</h3>
                        <div className="tabs" role="tablist">
                            <button
                                type="button"
                                role="tab"
                                aria-selected={kind == "ingredient"}
                                className={"tab" + (" on" if kind == "ingredient" else "")}
                                onClick={lambda { pick_kind("ingredient"); }}
                            >Ingredient</button>
                            <button
                                type="button"
                                role="tab"
                                aria-selected={kind == "recipe"}
                                className={"tab" + (" on" if kind == "recipe" else "")}
                                onClick={lambda { pick_kind("recipe"); }}
                            >Another recipe</button>
                        </div>
                        <div className="inline-form">
                            <label className="field">
                                <span>{"Ingredient" if kind == "ingredient" else "Recipe"}</span>
                                <select
                                    value={target}
                                    onChange={lambda (e: any) { target = e.target.value; }}
                                ><option value="">Choose…</option>{options}</select>
                            </label>
                            <label className="field" style={{"flex": "0 1 130px"}}>
                                <span>Quantity ({unit_label
                                        if target != "" or kind == "recipe"
                                        else "unit"})</span>
                                <input
                                    value={qty}
                                    inputMode="decimal"
                                    onInput={lambda (e: any) { qty = e.target.value; }}
                                />
                            </label>
                            <button className="btn primary" type="submit" disabled={adding}>
                                {"Adding…" if adding else "Add"}
                            </button>
                        </div>
                        {<p className="hint">Your larder is empty: <Link
                                to="/larder"
                            >add ingredients</Link> first.</p>
                            if kind == "ingredient" and len(ingredients) == 0
                            else None}
                        <Problem message={useProblem} />
                    </form>
                </div>
                <div className="card">
                    <h2>Steps</h2>
                    {<p className="empty">No steps written yet.</p>
                        if len(d.steps) == 0
                        else <ol className="steps">
                            {[<li key={str(n)}>{s}</li> for (n, s) in enumerate(d.steps)]}
                        </ol>}
                </div>
            </div>
            <div className="stack">
                <div className="card">
                    <h2>Allergens</h2>
                    {<p className="empty">No allergens, however deep it goes.</p>
                        if len(d.allergens) == 0
                        else <ul className="allergen-list">
                            {[
                                <li key={a.allergen}>
                                    <div className="actions">
                                        <span className="chip allergen">{a.allergen}</span>
                                        <span className="path">
                                            {"from " + ", ".join(a.recipes)
                                                if len(a.recipes) > 0
                                                else ""}
                                            {(" and " if len(a.recipes) > 0 else "")
                                                + "from an ingredient used directly"
                                                if a.direct
                                                else ""}
                                        </span>
                                    </div>
                                    {[
                                        <span key={" → ".join(p)} className="path">
                                            {" → ".join(p)}
                                        </span>
                                        for p in a.paths
                                    ]}
                                </li>
                                for a in d.allergens
                            ]}
                        </ul>}
                </div>
                <div className="card">
                    <h2>Used in</h2>
                    {<p className="empty">No other recipe uses this one.</p>
                        if len(d.used_in) == 0
                        else <ul className="rows">
                            {[
                                <li key={r.id} className="row">
                                    <Link to={"/recipe/" + r.id}><strong>{r.name}</strong></Link>
                                    <span className={"chip " + ("recipe" if r.direct else "plain")}>
                                        {"directly" if r.direct else "through another recipe"}
                                    </span>
                                </li>
                                for r in d.used_in
                            ]}
                        </ul>}
                </div>
                <Substitutes key={id} recipeId={id} allergens={[a.allergen for a in d.allergens]} />
            </div>
        </div>
    </section>;
}
