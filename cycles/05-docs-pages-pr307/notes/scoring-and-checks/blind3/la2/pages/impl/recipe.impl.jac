impl page(id: str) -> JsxPage {
    has r: RecipeDetail | None = None;
    has loading: bool = True;
    has load_error: str = "";
    has missing: bool = False;
    has ingredients: list[IngredientView] = [];
    has recipes: list[RecipeSummary] = [];
    has pick: str = "";
    has qty: str = "";
    has adding: bool = False;
    has add_error: str = "";
    has editing: bool = False;
    has e_name: str = "";
    has e_servings: str = "";
    has e_steps: str = "";
    has e_error: str = "";
    has saving: bool = False;
    has sub_allergen: str = "";
    has sub_busy: bool = False;
    has sub_error: str = "";
    has subs: SuggestionReply | None = None;

    async def load {
        loading = True;
        load_error = "";
        try {
            got = await get_recipe(id);
            missing = got is None;
            r = got;
            ingredients = await list_ingredients();
            recipes = await list_recipes();
        } except RemoteError as err {
            load_error = f"Couldn't load this recipe: {err.detail}";
        }
        loading = False;
    }

    async can with [id] entry {
        r = None;
        editing = False;
        pick = "";
        qty = "";
        add_error = "";
        await load();
    }

    def unit_for(target: str) -> str {
        for i in ingredients {
            if i.id == target {
                return i.unit;
            }
        }
        if target != "" {
            return "servings";
        }
        return "";
    }

    async def add(e: any) {
        e.preventDefault();
        amount_given = float(qty) if qty.strip() != "" else 0.0;
        if pick == "" {
            add_error = "Pick an ingredient or a recipe.";
            return;
        }
        if isNaN(amount_given) or amount_given <= 0 {
            add_error = "Give a quantity more than 0.";
            return;
        }
        adding = True;
        add_error = "";
        try {
            done = await add_use(id, pick, amount_given);
            if done.ok {
                pick = "";
                qty = "";
                await load();
            } else {
                add_error = done.error;
            }
        } except RemoteError as err {
            add_error = f"Couldn't add it: {err.detail}";
        }
        adding = False;
    }

    async def drop_use(target: str) {
        try {
            done = await remove_use(id, target);
            if not done.ok {
                add_error = done.error;
            }
            await load();
        } except RemoteError as err {
            add_error = f"Couldn't remove it: {err.detail}";
        }
    }

    def start_edit {
        if r is not None {
            e_name = r.name;
            e_servings = str(r.servings);
            e_steps = "\n".join(r.steps);
            e_error = "";
            editing = True;
        }
    }

    async def save(e: any) {
        e.preventDefault();
        count = int(e_servings) if e_servings.strip().isdigit() else 0;
        if count < 1 {
            e_error = "Servings must be a whole number, 1 or more.";
            return;
        }
        saving = True;
        try {
            done = await save_recipe(id, e_name, count, e_steps.split("\n"));
            if done.ok {
                editing = False;
                await load();
            } else {
                e_error = done.error;
            }
        } except RemoteError as err {
            e_error = f"Couldn't save: {err.detail}";
        }
        saving = False;
    }

    async def ask_substitutes {
        chosen = sub_allergen;
        if chosen == "" and r is not None and len(r.allergens) > 0 {
            chosen = r.allergens[0].allergen;
        }
        if chosen == "" {
            return;
        }
        sub_allergen = chosen;
        sub_busy = True;
        sub_error = "";
        subs = None;
        try {
            reply = await suggest_substitutes(id, chosen);
            if reply.ok {
                subs = reply;
            } else {
                sub_error = reply.error;
            }
        } except RemoteError as err {
            sub_error = f"Couldn't reach Larder's server: {err.detail}";
        }
        sub_busy = False;
    }

    async def remove_recipe {
        if r is None or not window.confirm(f"Delete {r.name}?") {
            return;
        }
        try {
            done = await delete_recipe(id);
            if done.ok {
                navigate("/recipes");
            } else {
                load_error = done.error;
            }
        } except RemoteError as err {
            load_error = f"Couldn't delete: {err.detail}";
        }
    }

    if r is None {
        return <div>
            <p><Link to="/recipes">← Recipes</Link></p>
            <Notice text={load_error} onRetry={load} />
            {<Spinner label="Loading recipe…" /> if loading else None}
            {<div className="card empty">That recipe isn't in your larder. <Link
                    to="/recipes"
                >See your recipes</Link></div>
                if missing and not loading
                else None}
        </div>;
    }

    others = [x for x in recipes if x.id != id];
    unit_label = unit_for(pick);

    return <div>
        <p><Link to="/recipes">← Recipes</Link></p>
        <div className="page-head">
            <div>
                <h1>{r.name}</h1>
                <p>Makes {r.servings} {"serving" if r.servings == 1 else "servings"}</p>
            </div>
            <div className="row">
                <button type="button" onClick={start_edit}>Edit</button>
                <button type="button" className="danger" onClick={remove_recipe}>Delete</button>
            </div>
        </div>
        <Notice text={load_error} onRetry={load} />
        {<section className="card" aria-labelledby="edit-head">
            <h2 id="edit-head">Edit recipe</h2>
            <form className="stack" onSubmit={save}>
                <div className="row" style={{"alignItems": "flex-end"}}>
                    <label className="field" style={{"flex": "3"}}>Name
                        <input
                            value={e_name}
                            onInput={lambda (e: any) { e_name = e.target.value; }}
                        /></label>
                    <label className="field" style={{"flex": "1"}}>Servings
                        <input
                            inputMode="numeric"
                            value={e_servings}
                            onInput={lambda (e: any) { e_servings = e.target.value; }}
                        /></label>
                </div>
                <label className="field">Steps, one per line
                    <textarea
                        value={e_steps}
                        onInput={lambda (e: any) { e_steps = e.target.value; }}
                    /></label>
                {<div className="notice error" role="alert">{e_error}</div>
                    if e_error != ""
                    else None}
                <div className="row">
                    <button className="primary" type="submit" disabled={saving}>
                        {"Saving…" if saving else "Save"}
                    </button>
                    <button type="button" onClick={lambda { editing = False; }}>Cancel</button>
                </div>
            </form>
        </section>
            if editing
            else None}
        <section className="card">
            <div className="stats">
                <div className="stat">
                    <b>{money(r.cost_per_serving)}</b>
                    <span>per serving</span>
                </div>
                <div className="stat"><b>{money(r.cost_total)}</b><span>whole recipe</span></div>
                <div className="stat">
                    <b>{len(r.allergens)}</b>
                    <span>{"allergen" if len(r.allergens) == 1 else "allergens"}</span>
                </div>
            </div>
        </section>
        <div className="grid" style={{"marginTop": "1rem"}}>
            <div>
                <section className="card" aria-labelledby="uses-head">
                    <h2 id="uses-head">Uses</h2>
                    {<p
                        className="empty"
                    >Nothing yet. Add an ingredient, or another recipe such as a sauce.</p>
                        if len(r.uses) == 0
                        else None}
                    {<div className="table-wrap">
                        <table>
                            <thead>
                                <tr>
                                    <th>What</th>
                                    <th className="num">Quantity</th>
                                    <th className="num">Cost</th>
                                    <th>Allergens</th>
                                    <th><span className="sr-only">Actions</span></th>
                                </tr>
                            </thead>
                            <tbody>
                                {[
                                    <tr key={u.target_id}>
                                        <td>
                                            {<Link to={f"/recipe/{u.target_id}"}>
                                                <b>{u.name}</b>
                                            </Link>
                                                if u.kind == "recipe"
                                                else <b>{u.name}</b>}
                                            <div className="small muted">
                                                {"recipe" if u.kind == "recipe" else "ingredient"}
                                            </div>
                                        </td>
                                        <td className="num">{amount(u.qty)} {u.unit}</td>
                                        <td className="num">{money(u.cost)}</td>
                                        <td><AllergenTags items={u.allergens} /></td>
                                        <td className="num">
                                            <button
                                                className="small danger"
                                                type="button"
                                                aria-label={f"Remove {u.name}"}
                                                onClick={lambda { drop_use(u.target_id) }}
                                            >Remove</button>
                                        </td>
                                    </tr>
                                    for u in r.uses
                                ]}
                            </tbody>
                        </table>
                    </div>
                        if len(r.uses) > 0
                        else None}
                    <form className="stack" style={{"marginTop": "1rem"}} onSubmit={add}>
                        <h3>Add to this recipe</h3>
                        <div className="row" style={{"alignItems": "flex-end"}}>
                            <label
                                className="field"
                                style={{"flex": "3", "minWidth": "180px"}}
                            >Ingredient or recipe
                                <select
                                    value={pick}
                                    onChange={lambda (e: any) { pick = e.target.value; }}
                                >
                                    <option value="">Choose…</option>
                                    <optgroup label="Ingredients">
                                        {[
                                            <option
                                                key={i.id}
                                                value={i.id}
                                            >{i.name} ({i.unit})</option>
                                            for i in ingredients
                                        ]}
                                    </optgroup>
                                    <optgroup label="Recipes">
                                        {[
                                            <option key={x.id} value={x.id}>{x.name}</option>
                                            for x in others
                                        ]}
                                    </optgroup>
                                </select></label>
                            <label
                                className="field"
                                style={{"flex": "1", "minWidth": "110px"}}
                            >Quantity{f" ({unit_label})" if unit_label != "" else ""}<input
                                    inputMode="decimal"
                                    value={qty}
                                    placeholder={"1" if unit_label == "servings" else "100"}
                                    onInput={lambda (e: any) { qty = e.target.value; }}
                                /></label>
                            <button className="primary" type="submit" disabled={adding}>
                                {"Adding…" if adding else "Add"}
                            </button>
                        </div>
                        {<div className="notice error" role="alert">{add_error}</div>
                            if add_error != ""
                            else None}
                        {<p className="small muted">Your larder is empty: <Link
                                to="/"
                            >add ingredients</Link> first.</p>
                            if len(ingredients) == 0
                            else None}
                    </form>
                </section>
                <section className="card" aria-labelledby="steps-head">
                    <h2 id="steps-head">Steps</h2>
                    {<ol className="steps">
                        {[<li key={n}>{s}</li> for (n, s) in enumerate(r.steps)]}
                    </ol>
                        if len(r.steps) > 0
                        else <p className="muted">No steps written yet.</p>}
                </section>
            </div>
            <div>
                <section className="card" aria-labelledby="allergen-head">
                    <h2 id="allergen-head">Allergens</h2>
                    {<p className="muted">None of the allergens Larder tracks, at any depth.</p>
                        if len(r.allergens) == 0
                        else None}
                    <ul className="list">
                        {[
                            <li key={a.allergen}>
                                <span className="tag">{a.allergen}</span>
                                <span className="small">
                                    {"from its own ingredients" if a.direct else ""}
                                    {" and " if a.direct and len(a.via) > 0 else ""}
                                    {f"brought in by {', '.join(a.via)}" if len(a.via) > 0 else ""}
                                </span>
                                <div className="small muted">{"; ".join(a.paths)}</div>
                            </li>
                            for a in r.allergens
                        ]}
                    </ul>
                </section>
                {<section className="card" aria-labelledby="subs-head">
                    <h2 id="subs-head">Substitutes</h2>
                    <p
                        className="small muted"
                    >Pick an allergen and AI suggests swaps for the ingredients that bring it in.</p>
                    <div className="row">
                        <select
                            aria-label="Allergen to avoid"
                            style={{"flex": "1", "minWidth": "120px"}}
                            value={sub_allergen if sub_allergen != "" else r.allergens[0].allergen}
                            disabled={sub_busy}
                            onChange={lambda (e: any) {
                                sub_allergen = e.target.value;
                                subs = None;
                                sub_error = "";
                            }}
                        >
                            {[
                                <option key={a.allergen} value={a.allergen}>{a.allergen}</option>
                                for a in r.allergens
                            ]}
                        </select>
                        <button
                            className="primary"
                            type="button"
                            disabled={sub_busy}
                            onClick={ask_substitutes}
                        >{"Asking…" if sub_busy else "Suggest"}</button>
                    </div>
                    <div style={{"marginTop": "0.75rem"}}>
                        {<Spinner label="AI is thinking of swaps…" /> if sub_busy else None}
                        <Notice text={sub_error} onRetry={ask_substitutes} />
                        {<div>
                            {<p className="small muted">For {subs.allergen}, from {"; ".join(
                                    subs.sources
                                )}</p>
                                if len(subs.sources) > 0
                                else None}
                            {<p className="muted">{subs.error}</p> if subs.error != "" else None}
                            {[
                                <div key={n} className="suggestion">
                                    <div><b>{s.ingredient}</b> → <b>{s.substitute}</b></div>
                                    <div className="small muted">{s.reason}</div>
                                </div>
                                for (n, s) in enumerate(subs.items)
                            ]}
                        </div>
                            if subs is not None
                            else None}
                    </div>
                </section>
                    if len(r.allergens) > 0
                    else None}
                <section className="card" aria-labelledby="usedin-head">
                    <h2 id="usedin-head">Used in</h2>
                    {<p className="muted">No other recipe uses this one.</p>
                        if len(r.used_in) == 0
                        else None}
                    <ul className="list">
                        {[
                            <li key={u.id}>
                                <Link to={f"/recipe/{u.id}"}>{u.name}</Link>
                                <span className="small muted"> · {"directly"
                                        if u.direct
                                        else "through another recipe"}</span>
                            </li>
                            for u in r.used_in
                        ]}
                    </ul>
                </section>
            </div>
        </div>
    </div>;
}
