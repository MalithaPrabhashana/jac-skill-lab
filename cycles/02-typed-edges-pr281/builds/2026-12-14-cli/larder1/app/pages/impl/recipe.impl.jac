impl page(id: str) -> JsxPage {
    has detail: RecipeDetail | None = None;
    has loading: bool = True;
    has load_error: str = "";
    has missing: bool = False;
    has ingredients: list[IngredientView] = [];
    has recipes: list[RecipeSummary] = [];
    has kind: str = "ingredient";
    has target: str = "";
    has qty: str = "";
    has adding: bool = False;
    has use_problem: str = "";
    has editing: bool = False;
    has e_name: str = "";
    has e_servings: str = "";
    has e_steps: str = "";
    has edit_problem: str = "";
    has saving: bool = False;
    has sub_allergen: str = "";
    has sub_loading: bool = False;
    has sub_error: str = "";
    has sub_result: SubstituteResult | None = None;

    async def load {
        load_error = "";
        try {
            found: RecipeDetail | None = await recipe_detail(id);
            if found is None {
                missing = True;
            } else {
                missing = False;
                detail = found;
            }
            ings: list[IngredientView] = await list_ingredients();
            ingredients = ings;
            recs: list[RecipeSummary] = await list_recipes();
            recipes = recs;
        } except RemoteError as err {
            load_error = f"Couldn't load this recipe: {err.detail}";
        }
        loading = False;
    }

    async can with [id] entry {
        loading = True;
        detail = None;
        editing = False;
        await load();
    }

    def start_edit {
        if detail is not None {
            e_name = detail.name;
            e_servings = str(detail.servings);
            e_steps = "\n".join(detail.steps);
            edit_problem = "";
            editing = True;
        }
    }

    async def save_edit(e: any) {
        e.preventDefault();
        count = parseInt(e_servings);
        if isNaN(count) or count < 1 {
            edit_problem = "Servings must be a whole number of at least 1.";
            return;
        }
        saving = True;
        try {
            done: Outcome = await update_recipe(id, e_name, count, e_steps.split("\n"));
            if done.ok {
                editing = False;
                await load();
            } else {
                edit_problem = done.error;
            }
        } except RemoteError as err {
            edit_problem = f"Couldn't save: {err.detail}";
        }
        saving = False;
    }

    async def remove_recipe {
        if detail is None or not window.confirm(f"Delete {detail.name}? This can't be undone.") {
            return;
        }
        try {
            done: Outcome = await delete_recipe(id);
            if done.ok {
                navigate("/recipes");
            } else {
                window.alert(done.error);
            }
        } except RemoteError as err {
            window.alert(f"Couldn't delete it: {err.detail}");
        }
    }

    async def add(e: any) {
        e.preventDefault();
        amount_given = parseFloat(qty);
        if target == "" {
            use_problem = "Pick what the recipe uses.";
            return;
        }
        if isNaN(amount_given) or amount_given <= 0 {
            use_problem = "Give a quantity more than zero.";
            return;
        }
        adding = True;
        use_problem = "";
        try {
            done: Outcome = await add_use(id, kind, target, amount_given);
            if done.ok {
                target = "";
                qty = "";
                await load();
            } else {
                use_problem = done.error;
            }
        } except RemoteError as err {
            use_problem = f"Couldn't add it: {err.detail}";
        }
        adding = False;
    }

    async def change_qty(u: UseView, text: str) {
        value = parseFloat(text);
        if isNaN(value) or value <= 0 or value == u.quantity {
            return;
        }
        try {
            done: Outcome = await set_use_quantity(id, u.id, value);
            if not done.ok {
                window.alert(done.error);
            }
            await load();
        } except RemoteError as err {
            window.alert(f"Couldn't change it: {err.detail}");
        }
    }

    async def ask_substitutes {
        if detail is None {
            return;
        }
        chosen = sub_allergen;
        if chosen == "" and len(detail.allergens) > 0 {
            chosen = detail.allergens[0].allergen;
        }
        if chosen == "" {
            return;
        }
        sub_allergen = chosen;
        sub_loading = True;
        sub_error = "";
        sub_result = None;
        try {
            got: SubstituteResult = await suggest_substitutes(id, chosen);
            if got.ok {
                sub_result = got;
            } else {
                sub_error = got.error;
            }
        } except RemoteError as err {
            sub_error = f"Couldn't reach Larder: {err.detail}";
        }
        sub_loading = False;
    }

    async def drop_use(u: UseView) {
        try {
            done: Outcome = await remove_use(id, u.id);
            if not done.ok {
                window.alert(done.error);
            }
            await load();
        } except RemoteError as err {
            window.alert(f"Couldn't remove it: {err.detail}");
        }
    }

    if loading {
        return <Spinner label="Loading recipe…" />;
    }
    if load_error != "" {
        return <ErrorBox message={load_error} onRetry={load} />;
    }
    if missing or detail is None {
        return <div className="card">
            <p className="empty">This recipe isn't in your larder. <Link
                    to="/recipes"
                >Back to recipes</Link></p>
        </div>;
    }
    d = detail;
    picked_unit = "";
    for it in ingredients {
        if it.id == target {
            picked_unit = it.unit;
        }
    }
    unit_label = (
        "servings" if kind == "recipe" else (picked_unit if picked_unit != "" else "qty")
    );
    options = [
        <option key={it.id} value={it.id}>{it.name} ({it.unit})</option>
        for it in ingredients
    ]
        if kind == "ingredient"
        else [
            <option key={r.id} value={r.id}>{r.name} (makes {r.servings})</option>
            for r in recipes
            if r.id != id
        ];
    return <section className="page">
        <div className="row between wrap">
            <div className="page-head">
                <Link to="/recipes" className="muted small">← Recipes</Link>
                <h1>{d.name}</h1>
                <p className="muted">Makes {d.servings} serving{"" if d.servings == 1 else "s"}</p>
            </div>
            <div className="row center">
                <button className="btn" onClick={start_edit}>Edit</button>
                <button className="btn danger" onClick={remove_recipe}>Delete</button>
            </div>
        </div>
        {<form className="card stack" onSubmit={save_edit}>
            <h2>Edit recipe</h2>
            <div className="row wrap">
                <label className="field grow">Name
                        <input
                        value={e_name}
                        onInput={lambda (e: any) { e_name = e.target.value; }}
                    /></label>
                <label className="field">Servings
                        <input
                        type="number"
                        min="1"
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
            {<div className="error-box" role="alert">{edit_problem}</div>
                if edit_problem != ""
                else None}
            <div className="row">
                <button type="submit" className="btn primary" disabled={saving}>
                    {"Saving…" if saving else "Save"}
                </button>
                <button
                    type="button"
                    className="btn ghost"
                    onClick={lambda { editing = False; }}
                >Cancel</button>
            </div>
        </form>
            if editing
            else None}
        <div className="card stats">
            <div className="stat">
                <span className="muted small">Cost per serving</span>
                <span className="stat-value">{money(d.cost_per_serving)}</span>
            </div>
            <div className="stat">
                <span className="muted small">Whole recipe</span>
                <span className="stat-value">{money(d.total_cost)}</span>
            </div>
            <div className="stat">
                <span className="muted small">Contains</span>
                <span>
                    <AllergenChips
                        allergens={[a.allergen for a in d.allergens]}
                        empty="No listed allergens"
                    />
                </span>
            </div>
        </div>
        <div className="card stack">
            <h2>Uses</h2>
            {<p
                className="empty"
            >Nothing yet. Add ingredients, or other recipes such as a sauce or a dough.</p>
                if len(d.uses) == 0
                else <div className="table-wrap">
                    <table className="table">
                        <thead>
                            <tr>
                                <th></th>
                                <th>Name</th>
                                <th className="num">Quantity</th>
                                <th>Unit</th>
                                <th className="num">Cost</th>
                                <th>Allergens</th>
                                <th></th>
                            </tr>
                        </thead>
                        <tbody>
                            {[
                                <tr key={u.id}>
                                    <td><span className={"kind " + u.kind}>{u.kind}</span></td>
                                    <td className="strong">
                                        {<Link to={"/recipe/" + u.target_id}>{u.name}</Link>
                                            if u.kind == "recipe"
                                            else u.name}
                                    </td>
                                    <td className="num">
                                        <input
                                            key={u.id + "-" + str(u.quantity)}
                                            className="qty"
                                            aria-label={"Quantity of " + u.name}
                                            inputMode="decimal"
                                            size={6}
                                            defaultValue={amount(u.quantity)}
                                            onBlur={lambda (e: any) { change_qty(u, e.target.value) }}
                                            onKeyDown={lambda (e: any) { e.target.blur() if e.key == "Enter" else None }}
                                        />
                                    </td>
                                    <td>{u.unit}</td>
                                    <td className="num">{money(u.cost)}</td>
                                    <td><AllergenChips allergens={u.allergens} /></td>
                                    <td className="actions">
                                        <button
                                            className="btn small danger"
                                            onClick={lambda { drop_use(u) }}
                                        >Remove</button>
                                    </td>
                                </tr>
                                for u in d.uses
                            ]}
                        </tbody>
                        <tfoot>
                            <tr>
                                <td></td>
                                <td>Total</td>
                                <td></td>
                                <td></td>
                                <td className="num">{money(d.total_cost)}</td>
                                <td></td>
                                <td></td>
                            </tr>
                        </tfoot>
                    </table>
                </div>}
            <form className="row wrap add-use" onSubmit={add}>
                <label className="field">Add
                    <select
                        value={kind}
                        onChange={lambda (e: any) {
                            kind = e.target.value;
                            target = "";
                        }}
                    >
                        <option value="ingredient">Ingredient</option>
                        <option value="recipe">Recipe</option>
                    </select></label>
                <label className="field grow">
                    {"Ingredient" if kind == "ingredient" else "Recipe"}
                    <select value={target} onChange={lambda (e: any) { target = e.target.value; }}>
                        <option value="">Choose…</option>
                        {options}
                    </select>
                </label>
                <label className="field">Quantity ({unit_label})
                    <input
                        inputMode="decimal"
                        value={qty}
                        placeholder={"1" if kind == "recipe" else "100"}
                        onInput={lambda (e: any) { qty = e.target.value; }}
                    /></label>
                <button type="submit" className="btn primary" disabled={adding}>
                    {"Adding…" if adding else "Add"}
                </button>
            </form>
            {<p className="hint">Your larder is empty. <Link
                    to="/ingredients"
                >Add ingredients</Link> first.</p>
                if kind == "ingredient" and len(ingredients) == 0
                else None}
            {<div className="error-box" role="alert">{use_problem}</div>
                if use_problem != ""
                else None}
        </div>
        <div className="grid-2">
            <div className="card stack">
                <h2>Allergens</h2>
                {<p className="muted">None of the six listed allergens, at any depth.</p>
                    if len(d.allergens) == 0
                    else <ul className="allergen-list">
                        {[
                            <li key={a.allergen}>
                                <AllergenChips allergens={[a.allergen]} />
                                <div className="stack" style={{"gap": "2px"}}>
                                    {<span>In this recipe: <b>{", ".join(a.direct)}</b></span>
                                        if len(a.direct) > 0
                                        else None}
                                    {<span>Brought in by {[
                                            <span key={v}>{<b>,</b> if i > 0 else None} <Link
                                                    to={"/recipe/" + ([r.id for r in recipes if r.name == v] + [""])[0]}
                                                ><b>{v}</b></Link></span>
                                            for (i, v) in enumerate(a.via)
                                        ]}</span>
                                        if len(a.via) > 0
                                        else None}
                                    {[<span key={p} className="path">{p}</span> for p in a.paths]}
                                </div>
                            </li>
                            for a in d.allergens
                        ]}
                    </ul>}
            </div>
            <div className="card stack">
                <h2>Used in</h2>
                {<p className="muted">No other recipe uses this one.</p>
                    if len(d.used_in) == 0
                    else <ul className="allergen-list">
                        {[
                            <li key={u.id}>
                                <Link to={"/recipe/" + u.id} className="strong">{u.name}</Link>
                                <span className="kind">
                                    {"directly" if u.direct else "indirectly"}
                                </span>
                                {<span className="path">{u.path} → {d.name}</span>
                                    if not u.direct
                                    else None}
                            </li>
                            for u in d.used_in
                        ]}
                    </ul>}
            </div>
        </div>
        {<div className="card stack">
            <div className="row between wrap">
                <div>
                    <h2>✨ Substitutes</h2>
                    <p
                        className="muted small"
                        style={{"margin": "0"}}
                    >Pick an allergen and AI suggests swaps for the ingredients that bring it in.</p>
                </div>
                <div className="row center">
                    <select
                        aria-label="Allergen to avoid"
                        value={sub_allergen if sub_allergen != "" else d.allergens[0].allergen}
                        disabled={sub_loading}
                        onChange={lambda (e: any) {
                            sub_allergen = e.target.value;
                            sub_result = None;
                            sub_error = "";
                        }}
                    >
                        {[
                            <option
                                key={a.allergen}
                                value={a.allergen}
                            >Without {a.allergen}</option>
                            for a in d.allergens
                        ]}
                    </select>
                    <button
                        className="btn primary"
                        disabled={sub_loading}
                        onClick={ask_substitutes}
                    >{"Asking…" if sub_loading else "Suggest substitutes"}</button>
                </div>
            </div>
            {<Spinner label="Asking AI for substitutes…" /> if sub_loading else None}
            {<ErrorBox message={sub_error} onRetry={ask_substitutes} />
                if sub_error != "" and not sub_loading
                else None}
            {<div className="stack">
                <p
                    className="muted small"
                    style={{"margin": "0"}}
                >{sub_result.allergen} comes from: {", ".join(sub_result.ingredients)}</p>
                <ul className="suggestions">
                    {[
                        <li key={str(i)}>
                            <div><b>{s.ingredient}</b> → <b className="accent">
                                    {s.substitute}
                                </b></div>
                            <div className="muted small">{s.reason}</div>
                        </li>
                        for (i, s) in enumerate(sub_result.suggestions)
                    ]}
                </ul>
                <p
                    className="hint"
                    style={{"margin": "0"}}
                >Suggestions from AI: check labels before cooking for someone with an allergy.</p>
            </div>
                if sub_result is not None and not sub_loading
                else None}
        </div>
            if len(d.allergens) > 0
            else None}
        <div className="card">
            <h2>Steps</h2>
            {<p className="muted">No steps written yet.</p>
                if len(d.steps) == 0
                else <ol className="steps">
                    {[<li key={str(i)}>{s}</li> for (i, s) in enumerate(d.steps)]}
                </ol>}
        </div>
    </section>;
}
