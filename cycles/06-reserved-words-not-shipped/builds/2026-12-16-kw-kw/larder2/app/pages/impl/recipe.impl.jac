impl page(id: str) -> JsxPage {
    has detail: RecipeDetail | None = None;
    has loading: bool = True;
    has missing: bool = False;
    has load_error: str = "";
    has flash: str = "";
    has ingredients: list[IngredientInfo] = [];
    has recipes: list[RecipeCard] = [];
    has editing: bool = False;
    has e_name: str = "";
    has e_servings: str = "";
    has e_steps: str = "";
    has e_busy: bool = False;
    has e_error: str = "";
    has add_kind: str = "ingredient";
    has add_target: str = "";
    has add_qty: str = "";
    has add_busy: bool = False;
    has add_error: str = "";
    has use_edit: str = "";
    has use_qty: str = "";
    has use_error: str = "";
    has swap_allergen: str = "";
    has swap_busy: bool = False;
    has swap_error: str = "";
    has swaps: list[Swap] = [];
    has culprits: list[str] = [];
    has swap_for: str = "";

    async def load {
        try {
            found = await get_recipe(id);
            if found is None {
                missing = True;
            } else {
                missing = False;
                detail = found;
            }
            ingredients = await list_ingredients();
            recipes = await list_recipes();
            load_error = "";
        } except RemoteError as err {
            load_error = error_text(err, "load this recipe");
        }
        loading = False;
    }

    async can with [id] entry {
        loading = True;
        detail = None;
        editing = False;
        flash = "";
        add_error = "";
        use_edit = "";
        swaps = [];
        culprits = [];
        swap_error = "";
        swap_for = "";
        await load();
    }

    async def ask_swaps(allergen: str) {
        swap_error = "";
        swaps = [];
        culprits = [];
        swap_for = allergen;
        swap_busy = True;
        try {
            result = await suggest_substitutes(id, allergen);
            culprits = result.culprits;
            if result.ok {
                swaps = result.swaps;
            } else {
                swap_error = result.error
                    if result.error != ""
                    else "The AI couldn't suggest substitutes. Try again.";
            }
        } except RemoteError as err {
            swap_error = error_text(err, "reach the AI");
        }
        swap_busy = False;
    }

    def start_edit(d: RecipeDetail) {
        e_name = d.name;
        e_servings = str(d.servings);
        e_steps = "\n".join(d.steps);
        e_error = "";
        editing = True;
    }

    async def save_details(e: any) {
        e.preventDefault();
        e_error = "";
        servings = int(float(e_servings)) if e_servings.strip() != "" else 0;
        e_busy = True;
        try {
            done = await update_recipe(id, e_name, servings, e_steps.split("\n"));
            if done.ok {
                editing = False;
                flash = done.message;
                await load();
            } else {
                e_error = done.message;
            }
        } except RemoteError as err {
            e_error = error_text(err, "save the recipe");
        }
        e_busy = False;
    }

    async def drop_recipe {
        if not window.confirm("Delete this recipe? This can't be undone.") {
            return;
        }
        try {
            done = await delete_recipe(id);
            if done.ok {
                navigate("/");
            } else {
                flash = "";
                load_error = done.message;
            }
        } except RemoteError as err {
            load_error = error_text(err, "delete the recipe");
        }
    }

    async def add(e: any) {
        e.preventDefault();
        add_error = "";
        flash = "";
        if add_target == "" {
            add_error = "Pick an ingredient or a recipe to add.";
            return;
        }
        qty = float(add_qty) if add_qty.strip() != "" else 0.0;
        if not (qty > 0) {
            add_error = "Enter a quantity greater than 0.";
            return;
        }
        add_busy = True;
        try {
            done = await add_use(id, add_kind, add_target, qty);
            if done.ok {
                flash = done.message;
                add_target = "";
                add_qty = "";
                await load();
            } else {
                add_error = done.message;
            }
        } except RemoteError as err {
            add_error = error_text(err, "add it");
        }
        add_busy = False;
    }

    async def save_use(use_id: str) {
        use_error = "";
        qty = float(use_qty) if use_qty.strip() != "" else 0.0;
        try {
            done = await change_use(id, use_id, qty);
            if done.ok {
                use_edit = "";
                flash = done.message;
                await load();
            } else {
                use_error = done.message;
            }
        } except RemoteError as err {
            use_error = error_text(err, "save the quantity");
        }
    }

    async def take_out(u: UseLine) {
        flash = "";
        use_error = "";
        try {
            done = await remove_use(id, u.id);
            if done.ok {
                flash = done.message;
                await load();
            } else {
                use_error = done.message;
            }
        } except RemoteError as err {
            use_error = error_text(err, "take it out");
        }
    }

    def pick_kind(kind: str) {
        add_kind = kind;
        add_target = "";
        add_error = "";
    }

    def start_use_edit(u: UseLine) {
        use_edit = u.id;
        use_qty = amount(u.qty);
        use_error = "";
    }

    if loading and detail is None {
        return <Loading text="Loading the recipe…" />;
    }
    if missing {
        return <div className="card empty">
            <h2>Recipe not found</h2>
            <p>It may have been deleted, or it belongs to someone else.</p>
            <Link to="/" className="button">Back to recipes</Link>
        </div>;
    }
    d = detail;
    if d is None {
        return <div className="stack">
            <Notice
                kind="error"
                text={load_error if load_error != "" else "Couldn't load this recipe."}
                retry={load}
            />
        </div>;
    }

    picked_unit = "";
    for i in ingredients {
        if i.id == add_target {
            picked_unit = i.unit;
        }
    }
    unit_label = (
        "servings" if add_kind == "recipe" else (picked_unit if picked_unit != "" else "qty")
    );
    others = [c for c in recipes if c.id != d.id];
    used_now = [u.target_id for u in d.uses];
    listed = [t.allergen for t in d.allergens];
    chosen = swap_allergen if swap_allergen in listed else (listed[0] if len(listed) > 0 else "");

    return <div className="stack">
        <div className="page-head">
            <div>
                <p className="small"><Link to="/">← Recipes</Link></p>
                <h1>{d.name}</h1>
                <p>Serves {d.servings}</p>
            </div>
            <div className="row">
                <button
                    type="button"
                    className="secondary"
                    onClick={lambda { start_edit(d); }}
                >Edit details</button>
                <button type="button" className="danger" onClick={drop_recipe}>Delete</button>
            </div>
        </div>
        <Notice kind="ok" text={flash} />
        <Notice kind="error" text={load_error} retry={load} />
        {<form className="card stack" onSubmit={save_details} aria-label="Edit recipe">
            <h2 style={{"margin": "0"}}>Edit details</h2>
            <div className="form-grid">
                <label>Name<input
                        value={e_name}
                        onInput={lambda (e: any) { e_name = e.target.value; }}
                    /></label>
                <label>Servings<input
                        type="number"
                        min="1"
                        step="1"
                        value={e_servings}
                        onInput={lambda (e: any) { e_servings = e.target.value; }}
                    /></label>
            </div>
            <label>Steps, one per line<textarea
                    value={e_steps}
                    rows={8}
                    onInput={lambda (e: any) { e_steps = e.target.value; }}
                /></label>
            <Notice kind="error" text={e_error} />
            <div className="row">
                <button type="submit" disabled={e_busy}>{"Saving…" if e_busy else "Save"}</button>
                <button
                    type="button"
                    className="secondary"
                    onClick={lambda { editing = False; }}
                >Cancel</button>
            </div>
        </form>
            if editing
            else None}
        <section className="card stats" aria-label="Cost">
            <div className="stat">
                <span className="value">{money(d.cost_per_serving)}</span>
                <span className="label">per serving</span>
            </div>
            <div className="stat">
                <span className="value">{money(d.batch_cost)}</span>
                <span className="label">whole recipe</span>
            </div>
            <div className="stat">
                <span className="value">{d.servings}</span>
                <span className="label">servings</span>
            </div>
            <div className="stat">
                <span className="value">{len(d.allergens)}</span>
                <span className="label">allergens</span>
            </div>
        </section>
        <div className="grid-2">
            <div className="stack">
                <section className="card stack" aria-label="What it uses">
                    <h2 style={{"margin": "0"}}>What it uses</h2>
                    <Notice kind="error" text={use_error} />
                    {<p
                        className="muted"
                        style={{"margin": "0"}}
                    >Nothing yet. Add ingredients from your larder, or other recipes such as a sauce or a dough.</p>
                        if len(d.uses) == 0
                        else <div className="table-wrap">
                            <table>
                                <thead>
                                    <tr>
                                        <th>Item</th>
                                        <th className="num">Quantity</th>
                                        <th className="num">Cost</th>
                                        <th className="hide-sm">Allergens</th>
                                        <th><span className="sr-only">Actions</span></th>
                                    </tr>
                                </thead>
                                <tbody>
                                    {[
                                        <tr key={u.id}>
                                            <td>
                                                {<Link to={"/recipe/" + u.target_id}>{u.name}</Link>
                                                    if u.kind == "recipe"
                                                    else <span>{u.name}</span>}
                                                {<div className="small muted">recipe</div>
                                                    if u.kind == "recipe"
                                                    else None}
                                            </td>
                                            <td className="num">
                                                {<span
                                                    className="row"
                                                    style={{"justifyContent": "flex-end", "flexWrap": "nowrap"}}
                                                >
                                                    <input
                                                        type="number"
                                                        min="0"
                                                        step="any"
                                                        aria-label={"Quantity of " + u.name}
                                                        value={use_qty}
                                                        onInput={lambda (e: any) { use_qty = e.target.value; }}
                                                        style={{"width": "6rem"}}
                                                    />
                                                    <button
                                                        type="button"
                                                        onClick={lambda { save_use(u.id) }}
                                                    >Save</button>
                                                </span>
                                                    if use_edit == u.id
                                                    else <span>{amount(u.qty)} {u.unit}</span>}
                                            </td>
                                            <td className="num">
                                                {money(u.cost)
                                                    if u.cost > 0
                                                    else <span
                                                        className="muted"
                                                        title="No price yet"
                                                    >—</span>}
                                            </td>
                                            <td className="hide-sm">
                                                <AllergenChips
                                                    allergens={u.allergens}
                                                    none_text="—"
                                                />
                                            </td>
                                            <td className="num">
                                                {<button
                                                    type="button"
                                                    className="ghost"
                                                    onClick={lambda { use_edit = ""; }}
                                                >Cancel</button>
                                                    if use_edit == u.id
                                                    else <button
                                                        type="button"
                                                        className="ghost"
                                                        aria-label={"Change quantity of " + u.name}
                                                        onClick={lambda { start_use_edit(u); }}
                                                    >Edit</button>}
                                                <button
                                                    type="button"
                                                    className="danger"
                                                    aria-label={"Take out " + u.name}
                                                    onClick={lambda { take_out(u) }}
                                                >Remove</button>
                                            </td>
                                        </tr>
                                        for u in d.uses
                                    ]}
                                </tbody>
                            </table>
                        </div>}
                    <form
                        className="stack"
                        onSubmit={add}
                        aria-label="Add to recipe"
                        style={{"borderTop": "1px solid var(--border)", "paddingTop": "1rem"}}
                    >
                        <div className="tabs" role="tablist" style={{"marginBottom": "0"}}>
                            <button
                                type="button"
                                role="tab"
                                aria-selected={add_kind == "ingredient"}
                                className={"active" if add_kind == "ingredient" else ""}
                                onClick={lambda { pick_kind("ingredient"); }}
                            >Add ingredient</button>
                            <button
                                type="button"
                                role="tab"
                                aria-selected={add_kind == "recipe"}
                                className={"active" if add_kind == "recipe" else ""}
                                onClick={lambda { pick_kind("recipe"); }}
                            >Add recipe</button>
                        </div>
                        <div className="row" style={{"alignItems": "flex-end"}}>
                            <label style={{"flex": "2 1 200px"}}>
                                {"Ingredient" if add_kind == "ingredient" else "Recipe"}
                                <select
                                    value={add_target}
                                    onChange={lambda (e: any) { add_target = e.target.value; }}
                                >
                                    <option value="">
                                        {"Choose an ingredient…"
                                            if add_kind == "ingredient"
                                            else "Choose a recipe…"}
                                    </option>
                                    {[
                                        <option key={i.id} value={i.id}>
                                            {i.name + (" (in recipe)" if i.id in used_now else "")}
                                        </option>
                                        for i in ingredients
                                    ]
                                        if add_kind == "ingredient"
                                        else [
                                            <option key={c.id} value={c.id}>
                                                {c.name
                                                    + (" (in recipe)" if c.id in used_now else "")}
                                            </option>
                                            for c in others
                                        ]}
                                </select>
                            </label>
                            <label style={{"flex": "1 1 110px"}}>Amount ({unit_label})
                                <input
                                    type="number"
                                    min="0"
                                    step="any"
                                    value={add_qty}
                                    onInput={lambda (e: any) { add_qty = e.target.value; }}
                                /></label>
                            <button type="submit" disabled={add_busy}>
                                {"Adding…" if add_busy else "Add"}
                            </button>
                        </div>
                        {<p
                            className="small muted"
                            style={{"margin": "0"}}
                        >Your larder is empty. <Link to="/larder">Add ingredients</Link> first.</p>
                            if add_kind == "ingredient" and len(ingredients) == 0
                            else None}
                        {<p
                            className="small muted"
                            style={{"margin": "0"}}
                        >You have no other recipes yet.</p>
                            if add_kind == "recipe" and len(others) == 0
                            else None}
                        <Notice kind="error" text={add_error} />
                    </form>
                </section>
                <section className="card" aria-label="Steps">
                    <h2>Steps</h2>
                    {<ol className="steps">
                        {[<li key={str(n)}>{s}</li> for (n, s) in enumerate(d.steps)]}
                    </ol>
                        if len(d.steps) > 0
                        else <p
                            className="muted"
                            style={{"margin": "0"}}
                        >No steps yet. Use “Edit details” to write them.</p>}
                </section>
            </div>
            <div className="stack">
                <section className="card stack" aria-label="Allergens">
                    <h2 style={{"margin": "0"}}>Allergens</h2>
                    {<p
                        className="muted"
                        style={{"margin": "0"}}
                    >None of gluten, dairy, egg, nuts, soy or fish, however deep you look.</p>
                        if len(d.allergens) == 0
                        else <div className="stack" style={{"gap": "0.75rem"}}>
                            {[
                                <div key={t.allergen}>
                                    <span className="chip">{t.allergen}</span>
                                    {<div className="small">In this recipe: {", ".join(
                                            t.ingredients
                                        )}</div>
                                        if len(t.ingredients) > 0
                                        else None}
                                    {<div className="small">Brought in by: {", ".join(t.via)}</div>
                                        if len(t.via) > 0
                                        else None}
                                    {<div className="trail">
                                        {[<div key={p}>{p}</div> for p in t.paths if " → " in p]}
                                    </div>
                                        if len(t.via) > 0
                                        else None}
                                </div>
                                for t in d.allergens
                            ]}
                        </div>}
                </section>
                <section className="card stack" aria-label="Substitutes">
                    <h2 style={{"margin": "0"}}>Swap out an allergen</h2>
                    {<p
                        className="muted"
                        style={{"margin": "0"}}
                    >This recipe has no allergens to swap out.</p>
                        if len(d.allergens) == 0
                        else <div className="stack">
                            <p
                                className="small muted"
                                style={{"margin": "0"}}
                            >Pick an allergen and AI suggests substitutes for the ingredients that bring it in.</p>
                            <div className="row" style={{"alignItems": "flex-end"}}>
                                <label style={{"flex": "1 1 140px"}}>Allergen
                                    <select
                                        value={chosen}
                                        disabled={swap_busy}
                                        onChange={lambda (e: any) { swap_allergen = e.target.value; }}
                                    >
                                        {[
                                            <option key={t.allergen} value={t.allergen}>
                                                {t.allergen}
                                            </option>
                                            for t in d.allergens
                                        ]}
                                    </select></label>
                                <button
                                    type="button"
                                    disabled={swap_busy}
                                    onClick={lambda { ask_swaps(chosen) }}
                                >{"Asking…" if swap_busy else "Suggest substitutes"}</button>
                            </div>
                            {<Loading text={"Asking AI for " + chosen + "-free substitutes…"} />
                                if swap_busy
                                else None}
                            <Notice
                                kind="error"
                                text={swap_error}
                                retry={(lambda { ask_swaps(swap_for) }) if swap_error != "" and not swap_busy else None}
                            />
                            {<p className="small" style={{"margin": "0"}}><strong>
                                    {swap_for.capitalize()}
                                </strong> comes from: {", ".join(culprits)}</p>
                                if len(culprits) > 0 and not swap_busy
                                else None}
                            {<div className="stack" style={{"gap": "0.5rem"}} aria-live="polite">
                                {[
                                    <div key={str(n)} className="suggestion">
                                        <div><span className="muted">{w.replaces} →</span> <strong>
                                                {w.suggestion}
                                            </strong></div>
                                        <div className="small muted">{w.reason}</div>
                                    </div>
                                    for (n, w) in enumerate(swaps)
                                ]}
                            </div>
                                if len(swaps) > 0 and not swap_busy
                                else None}
                        </div>}
                </section>
                <section className="card stack" aria-label="Used in">
                    <h2 style={{"margin": "0"}}>Used in</h2>
                    {<p className="muted" style={{"margin": "0"}}>No other recipe uses this one.</p>
                        if len(d.used_in) == 0
                        else <ul style={{"margin": "0", "paddingLeft": "1.1rem"}}>
                            {[
                                <li key={l.id}><Link to={"/recipe/" + l.id}>{l.name}</Link> <span
                                        className="small muted"
                                    >
                                        {"directly" if l.direct else "through another recipe"}
                                    </span></li>
                                for l in d.used_in
                            ]}
                        </ul>}
                </section>
            </div>
        </div>
    </div>;
}
