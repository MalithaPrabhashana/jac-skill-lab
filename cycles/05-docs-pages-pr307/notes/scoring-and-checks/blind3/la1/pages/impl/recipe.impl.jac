impl UseRow(
    u: UseView,
    onEdit: Callable[[UseView], None],
    onRemove: Callable[[UseView], Coroutine[any, any, None]],
) -> JsxElement {
    label = (
        <Link to={"/recipe/" + u.id}>{u.name}</Link>
            if u.kind == "recipe"
            else <span>{u.name}</span>
    );
    return <li className="use-row">
        <div className="ing-main">
            <span className="use-name">
                {<span className="badge" title="A recipe used in this one">recipe</span>
                    if u.kind == "recipe"
                    else None}
                {" " if u.kind == "recipe" else ""}
                {label}
            </span>
            <AllergenChips items={u.allergens} />
        </div>
        <span className="use-qty">
            {amount(u.qty, u.unit)
                if u.kind == "ingredient"
                else (trim_number(u.qty) + (" serving" if u.qty == 1.0 else " servings"))}
        </span>
        <span className="use-cost">{money(u.cost)}</span>
        <span className="row-actions">
            <button
                type="button"
                className="btn btn-ghost btn-small"
                onClick={lambda { onEdit(u); }}
                aria-label={"Change the amount of " + u.name}
            >Edit</button>
            <button
                type="button"
                className="btn btn-ghost btn-small danger"
                onClick={lambda { onRemove(u) }}
                aria-label={"Remove " + u.name}
            >Remove</button>
        </span>
    </li>;
}

impl AllergenBlock(t: AllergenTrace) -> JsxElement {
    return <li className="allergen-item">
        <span><span className={"chip chip-" + t.allergen}>{t.allergen}</span></span>
        {[
            <span key={s.kind + s.id} className="trail">
                {"from " if s.kind == "ingredient" else "through "}
                <strong>{s.name}</strong>
                {(" › " + " › ".join(s.path[1:])) if s.kind == "recipe" and len(s.path) > 1 else ""}
                {(" (also " + ", ".join([x for x in s.ingredients if x != s.path[-1]]) + ")")
                    if s.kind == "recipe" and len(s.ingredients) > 1
                    else ""}
            </span>
            for s in t.sources
        ]}
    </li>;
}

impl page(id: str) -> JsxPage {
    has recipe: RecipeDetail | None = None;
    has loading: bool = True;
    has missing: bool = False;
    has load_error: str = "";
    has choices: list[Choice] = [];
    has pick: str = "";
    has qty: str = "";
    has use_error: str = "";
    has adding: bool = False;
    has editing: bool = False;
    has edit_name: str = "";
    has edit_servings: str = "";
    has edit_steps: str = "";
    has edit_error: str = "";
    has saving: bool = False;
    has notice: str = "";

    async def load {
        loading = True;
        load_error = "";
        try {
            found = await get_recipe(id);
            recipe = found;
            missing = found is None;
            choices = await use_choices();
        } except RemoteError as problem {
            load_error = "Couldn't load this recipe: " + problem.detail;
        }
        loading = False;
    }

    async can with [id] entry {
        recipe = None;
        editing = False;
        pick = "";
        qty = "";
        use_error = "";
        notice = "";
        await load();
    }

    picked_choice = [c for c in choices if c.kind + ":" + c.id == pick];
    pick_unit = picked_choice[0].unit if len(picked_choice) > 0 else "";

    def start_edit_use(u: UseView) {
        pick = u.kind + ":" + u.id;
        qty = trim_number(u.qty);
        use_error = "";
    }

    async def add_use(e: any) {
        e.preventDefault();
        use_error = "";
        if pick == "" {
            use_error = "Pick an ingredient or a recipe.";
            return;
        }
        amount_value = parseFloat(qty);
        if isNaN(amount_value) or amount_value <= 0 {
            use_error = "Enter an amount more than zero.";
            return;
        }
        parts = pick.split(":");
        adding = True;
        try {
            done: Outcome = await set_use(id, parts[0], parts[1], amount_value);
            if done.ok {
                pick = "";
                qty = "";
                await load();
            } else {
                use_error = done.error;
            }
        } except RemoteError as problem {
            use_error = "Couldn't save: " + problem.detail;
        }
        adding = False;
    }

    async def drop_use(u: UseView) {
        try {
            await remove_use(id, u.kind, u.id);
            await load();
        } except RemoteError as problem {
            use_error = "Couldn't remove it: " + problem.detail;
        }
    }

    def open_edit {
        if recipe is not None {
            edit_name = recipe.name;
            edit_servings = str(recipe.servings);
            edit_steps = "\n".join(recipe.steps);
            edit_error = "";
            editing = True;
        }
    }

    async def save_details(e: any) {
        e.preventDefault();
        edit_error = "";
        count = parseInt(edit_servings);
        if isNaN(count) {
            edit_error = "Enter how many servings it makes.";
            return;
        }
        saving = True;
        try {
            done: Outcome = await save_recipe(
                id, RecipeInput(name=edit_name, servings=count, steps=edit_steps.split("\n"))
            );
            if done.ok {
                editing = False;
                notice = "Saved.";
                await load();
            } else {
                edit_error = done.error;
            }
        } except RemoteError as problem {
            edit_error = "Couldn't save: " + problem.detail;
        }
        saving = False;
    }

    async def drop_recipe {
        if recipe is None or not window.confirm(f"Delete the recipe {recipe.name}?") {
            return;
        }
        try {
            done: Outcome = await delete_recipe(id);
            if done.ok {
                navigate("/recipes");
            } else {
                notice = done.error;
            }
        } except RemoteError as problem {
            notice = "Couldn't delete: " + problem.detail;
        }
    }

    if recipe is None {
        return <div className="page">
            <Link to="/recipes" className="back">← Recipes</Link>
            <ErrorNote message={load_error} onRetry={load} />
            {<Spinner label="Loading the recipe…" /> if loading else None}
            {<div className="card">
                <EmptyState title="This recipe isn't in your larder.">
                    <Link to="/recipes" className="btn">See your recipes</Link>
                </EmptyState>
            </div>
                if missing and not loading
                else None}
        </div>;
    }

    r: RecipeDetail = recipe;
    ingredients = [c for c in choices if c.kind == "ingredient"];
    others = [c for c in choices if c.kind == "recipe" and c.id != r.id];

    return <div className="page">
        <div>
            <Link to="/recipes" className="back">← Recipes</Link>
            <header className="page-head">
                <div>
                    <h1>{r.name}</h1>
                    <p className="muted">Makes {r.servings} {"serving"
                            if r.servings == 1
                            else "servings"}</p>
                </div>
                <div className="actions">
                    <button type="button" className="btn" onClick={open_edit}>Edit details</button>
                    <button
                        type="button"
                        className="btn btn-ghost danger"
                        onClick={drop_recipe}
                    >Delete</button>
                </div>
            </header>
        </div>
        {<p className="notice" role="status">{notice}</p> if notice != "" else None}
        <ErrorNote message={load_error} onRetry={load} />
        {<section className="card" aria-labelledby="edit-details">
            <h2 id="edit-details">Edit details</h2>
            <form className="stack" onSubmit={save_details}>
                <div className="row-2">
                    <label className="field">
                        <span>Name</span>
                        <input
                            value={edit_name}
                            onInput={lambda (e: any) { edit_name = e.target.value; }}
                        />
                    </label>
                    <label className="field">
                        <span>Servings it makes</span>
                        <input
                            type="number"
                            min="1"
                            value={edit_servings}
                            onInput={lambda (e: any) { edit_servings = e.target.value; }}
                        />
                    </label>
                </div>
                <label className="field">
                    <span>Steps, one per line</span>
                    <textarea
                        rows={6}
                        value={edit_steps}
                        onInput={lambda (e: any) { edit_steps = e.target.value; }}
                    ></textarea>
                </label>
                {<p className="form-error" role="alert">{edit_error}</p>
                    if edit_error != ""
                    else None}
                <div className="actions">
                    <button type="submit" className="btn btn-primary" disabled={saving}>
                        {"Saving…" if saving else "Save"}
                    </button>
                    <button
                        type="button"
                        className="btn btn-ghost"
                        onClick={lambda { editing = False; }}
                    >Cancel</button>
                </div>
            </form>
        </section>
            if editing
            else None}
        <div className="stats">
            <div className="stat">
                <span className="stat-num">{money(r.cost_per_serving)}</span>
                <span className="stat-label">per serving</span>
            </div>
            <div className="stat">
                <span className="stat-num">{money(r.total_cost)}</span>
                <span className="stat-label">for the whole recipe</span>
            </div>
            <div className="stat">
                <span className="stat-num">{len(r.allergens)}</span>
                <span className="stat-label">{"allergen"
                        if len(r.allergens) == 1
                        else "allergens"}, at any depth</span>
            </div>
        </div>
        <div className="split split-wide">
            <div className="stack">
                <section className="card" aria-labelledby="uses-title">
                    <h2 id="uses-title">What it uses</h2>
                    {<p
                        className="muted"
                    >Nothing yet. Add ingredients from your larder, or other recipes in servings.</p>
                        if len(r.uses) == 0
                        else None}
                    <ul className="plain-list">
                        {[
                            <UseRow
                                key={u.kind + u.id}
                                u={u}
                                onEdit={start_edit_use}
                                onRemove={drop_use}
                            />
                            for u in r.uses
                        ]}
                    </ul>
                    <form className="add-use" onSubmit={add_use}>
                        <label className="field">
                            <span>Add or change</span>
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
                                            key={c.id}
                                            value={"ingredient:" + c.id}
                                        >{c.name} ({c.unit})</option>
                                        for c in ingredients
                                    ]}
                                </optgroup>
                                <optgroup label="Recipes (in servings)">
                                    {[
                                        <option key={c.id} value={"recipe:" + c.id}>
                                            {c.name}
                                        </option>
                                        for c in others
                                    ]}
                                </optgroup>
                            </select>
                        </label>
                        <label className="field">
                            <span>
                                {"Amount"
                                    if pick_unit == ""
                                    else (
                                        "Servings"
                                            if pick_unit == "serving"
                                            else "Amount (" + pick_unit + ")"
                                    )}
                            </span>
                            <input
                                inputMode="decimal"
                                value={qty}
                                placeholder="0"
                                onInput={lambda (e: any) { qty = e.target.value; }}
                            />
                        </label>
                        <button type="submit" className="btn btn-primary" disabled={adding}>
                            {"Saving…" if adding else "Save"}
                        </button>
                    </form>
                    {<p
                        className="form-error loop-error"
                        role="alert"
                        style={{"marginTop": "10px"}}
                    >{use_error}</p>
                        if use_error != ""
                        else None}
                    {<p className="hint" style={{"marginTop": "8px"}}>Your larder is empty. <Link
                            to="/larder"
                        >Add ingredients</Link> first.</p>
                        if len(ingredients) == 0
                        else None}
                </section>
                <section className="card" aria-labelledby="steps-title">
                    <h2 id="steps-title">Steps</h2>
                    {<ol className="steps">
                        {[<li key={str(i)}>{s}</li> for (i, s) in enumerate(r.steps)]}
                    </ol>
                        if len(r.steps) > 0
                        else <p className="muted">No steps yet. Use Edit details to write them.</p>}
                </section>
            </div>
            <div className="stack">
                <section className="card" aria-labelledby="allergens-title">
                    <h2 id="allergens-title">Allergens</h2>
                    {<ul className="plain-list allergen-list">
                        {[<AllergenBlock key={t.allergen} t={t} /> for t in r.allergens]}
                    </ul>
                        if len(r.allergens) > 0
                        else <p className="muted">None of the listed allergens, at any depth.</p>}
                </section>
                <SubstitutePanel recipe_id={r.id} allergens={[t.allergen for t in r.allergens]} />
                <section className="card" aria-labelledby="used-title">
                    <h2 id="used-title">Used in</h2>
                    {<ul className="plain-list stack">
                        {[
                            <li key={u.id}>
                                <Link to={"/recipe/" + u.id}>{u.name}</Link>
                                <span className="muted small">
                                    {" · directly" if u.depth == 1 else (" · through " + u.via)}
                                </span>
                            </li>
                            for u in r.used_in
                        ]}
                    </ul>
                        if len(r.used_in) > 0
                        else <p className="muted">No other recipe uses this one.</p>}
                </section>
            </div>
        </div>
    </div>;
}
