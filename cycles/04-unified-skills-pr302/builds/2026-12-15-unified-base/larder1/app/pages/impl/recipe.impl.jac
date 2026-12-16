impl page(id: str) -> JsxPage {
    has detail: RecipeDetail | None = None;
    has loading: bool = True;
    has problem: str = "";
    has ingredients: list[IngredientView] = [];
    has recipes: list[RecipeSummary] = [];
    has kind: str = "ingredient";
    has target: str = "";
    has qty: str = "";
    has use_problem: str = "";
    has adding: bool = False;
    has editing: bool = False;
    has name: str = "";
    has servings: str = "";
    has steps_text: str = "";
    has edit_problem: str = "";
    has saving: bool = False;
    has drafts: dict[str, str] = {};
    has avoid: str = "";
    has asking: bool = False;
    has swaps: SubstituteResult | None = None;
    has swap_problem: str = "";

    async def load {
        loading = True;
        problem = "";
        try {
            detail = await get_recipe(id);
            ingredients = await list_ingredients();
            recipes = await list_recipes();
        } except RemoteError as err {
            problem = "Couldn't load this recipe: " + err.detail;
        }
        loading = False;
    }

    async can with [id] entry {
        detail = None;
        editing = False;
        drafts = {};
        avoid = "";
        swaps = None;
        swap_problem = "";
        await load();
    }

    def start_edit {
        if detail is not None {
            name = detail.name;
            servings = str(detail.servings);
            steps_text = "\n".join(detail.steps);
            edit_problem = "";
            editing = True;
        }
    }

    async def save_edit(e: any) {
        e.preventDefault();
        edit_problem = "";
        count = 0;
        try {
            count = int(servings.strip());
        } except Exception {
            edit_problem = "Servings must be a whole number.";
            return;
        }
        saving = True;
        try {
            detail = await update_recipe(id, name, count, steps_text.split("\n"));
            editing = False;
        } except RemoteError as err {
            edit_problem = err.detail;
        }
        saving = False;
    }

    async def add_use(e: any) {
        e.preventDefault();
        use_problem = "";
        if target == "" {
            use_problem = "Pick "
                + ("an ingredient" if kind == "ingredient" else "a recipe")
                + " to add.";
            return;
        }
        amount = 0.0;
        try {
            amount = float(qty.strip());
        } except Exception {
            use_problem = "Enter the quantity as a number.";
            return;
        }
        if qty.strip() == "" or amount != amount {
            use_problem = "Enter the quantity as a number.";
            return;
        }
        adding = True;
        try {
            detail = await set_use(id, kind, target, amount);
            target = "";
            qty = "";
        } except RemoteError as err {
            use_problem = err.detail;
        }
        adding = False;
    }

    async def change_qty(u: UseView) {
        text = drafts.get(u.kind + u.id, "");
        if text.strip() == "" {
            return;
        }
        amount = 0.0;
        try {
            amount = float(text.strip());
        } except Exception {
            use_problem = "Enter the quantity as a number.";
            return;
        }
        use_problem = "";
        try {
            detail = await set_use(id, u.kind, u.id, amount);
            drafts = {k: v for (k, v) in drafts.items() if k != u.kind + u.id};
        } except RemoteError as err {
            use_problem = err.detail;
        }
    }

    async def drop_use(u: UseView) {
        use_problem = "";
        try {
            detail = await remove_use(id, u.kind, u.id);
        } except RemoteError as err {
            use_problem = err.detail;
        }
    }

    async def ask_swaps {
        if avoid == "" {
            swap_problem = "Pick an allergen first.";
            return;
        }
        swap_problem = "";
        swaps = None;
        asking = True;
        try {
            got: SubstituteResult = await ai_substitutes(id, avoid);
            if got.error != "" {
                swap_problem = got.error;
            } else {
                swaps = got;
            }
        } except RemoteError as err {
            swap_problem = "The AI request failed: " + err.detail;
        }
        asking = False;
    }

    def blur_on_enter(e: any) {
        if e.key == "Enter" {
            e.preventDefault();
            e.target.blur();
        }
    }

    async def remove_recipe {
        if detail is None {
            return;
        }
        if not window.confirm("Delete " + detail.name + "? This can't be undone.") {
            return;
        }
        try {
            await delete_recipe(id);
            navigate("/");
        } except RemoteError as err {
            problem = err.detail;
        }
    }

    if detail is None {
        return <div className="page">
            <ErrorBox message={problem} onRetry={load} />
            {<Spinner label="Loading recipe…" /> if loading else None}
            <Link to="/">← All recipes</Link>
        </div>;
    }
    r = detail;
    used_ids = [u.id for u in r.uses];
    options = [(i.id, i.name + " (" + i.unit + ")") for i in ingredients if i.id not in used_ids]
        if kind == "ingredient"
        else [
            (x.id, x.name + " (makes " + str(x.servings) + ")")
            for x in recipes
            if x.id != r.id and x.id not in used_ids
        ];
    picked_unit = "";
    for i in ingredients {
        if i.id == target {
            picked_unit = i.unit;
        }
    }
    qty_label = ("Quantity" + (" in " + picked_unit if picked_unit != "" else ""))
        if kind == "ingredient"
        else "Servings of it";

    return <div className="page">
        <div className="page-head">
            <div>
                <Link to="/" className="small">← All recipes</Link>
                <h1>{r.name}</h1>
                <p className="muted">Makes {r.servings} {"serving"
                        if r.servings == 1
                        else "servings"}</p>
            </div>
            <div className="row">
                <button className="btn" onClick={start_edit}>Edit details</button>
                <button className="btn danger" onClick={remove_recipe}>Delete</button>
            </div>
        </div>
        <ErrorBox message={problem} onRetry={load} />
        <div className="stat-row">
            <div className="stat">
                <div className="label">Cost per serving</div>
                <div className="value">{money(r.cost_per_serving)}</div>
            </div>
            <div className="stat">
                <div className="label">Whole recipe</div>
                <div className="value">{money(r.total_cost)}</div>
            </div>
            <div className="stat">
                <div className="label">Allergens</div>
                <div className="value">{len(r.allergens)}</div>
            </div>
            <div className="stat">
                <div className="label">Used in</div>
                <div className="value">{len(r.used_in)}</div>
            </div>
        </div>
        {<form className="card stack" onSubmit={save_edit}>
            <h2>Edit details</h2>
            <div className="row">
                <label className="field">Name
                    <input
                        value={name}
                        onInput={lambda (e: any) { name = e.target.value; }}
                    /></label>
                <label className="field">Servings it makes
                    <input
                        inputMode="numeric"
                        value={servings}
                        onInput={lambda (e: any) { servings = e.target.value; }}
                    /></label>
            </div>
            <label className="field">Steps, one per line
                <textarea
                    value={steps_text}
                    onInput={lambda (e: any) { steps_text = e.target.value; }}
                /></label>
            <ErrorBox message={edit_problem} />
            <div className="row">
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
            else None}
        <div className="grid-2" style={{"marginTop": "1.25rem"}}>
            <div className="stack">
                <section className="card">
                    <h2>Uses</h2>
                    {<p
                        className="empty"
                    >This recipe uses nothing yet. Add an ingredient or another recipe below.</p>
                        if len(r.uses) == 0
                        else None}
                    <ul className="list">
                        {[
                            <li key={u.kind + u.id} className="list-row">
                                <span className={"kind " + u.kind}>{u.kind}</span>
                                <div className="grow">
                                    <div className="title">
                                        {<Link to={"/recipe/" + u.id}>{u.name}</Link>
                                            if u.kind == "recipe"
                                            else u.name}
                                    </div>
                                    <div className="muted small">
                                        {money(u.cost)}
                                        {(" · " + ", ".join(u.allergens))
                                            if len(u.allergens) > 0
                                            else ""}
                                    </div>
                                </div>
                                <input
                                    className="qty"
                                    style={{"width": "5.5rem"}}
                                    aria-label={"Quantity of " + u.name}
                                    value={drafts.get(u.kind + u.id, qty_text(u.qty))}
                                    onInput={lambda (e: any) { drafts = {**drafts, u.kind + u.id: e.target.value}; }}
                                    onBlur={lambda { change_qty(u) }}
                                    onKeyDown={lambda (e: any) { blur_on_enter(e); }}
                                />
                                <span className="muted small">{u.unit}</span>
                                <button
                                    className="btn ghost small"
                                    aria-label={"Remove " + u.name}
                                    onClick={lambda { drop_use(u) }}
                                >✕</button>
                            </li>
                            for u in r.uses
                        ]}
                    </ul>
                    <form className="stack" style={{"marginTop": "0.8rem"}} onSubmit={add_use}>
                        <div className="segmented">
                            <button
                                type="button"
                                className={"seg active" if kind == "ingredient" else "seg"}
                                onClick={lambda {
                                    kind = "ingredient";
                                    target = "";
                                    use_problem = "";
                                }}
                            >Ingredient</button>
                            <button
                                type="button"
                                className={"seg active" if kind == "recipe" else "seg"}
                                onClick={lambda {
                                    kind = "recipe";
                                    target = "";
                                    use_problem = "";
                                }}
                            >Recipe</button>
                        </div>
                        <div className="row">
                            <label className="field" style={{"flex": "2"}}>
                                {"Ingredient" if kind == "ingredient" else "Recipe"}
                                <select
                                    name="target"
                                    value={target}
                                    onChange={lambda (e: any) { target = e.target.value; }}
                                >
                                    <option value="">Choose…</option>
                                    {[
                                        <option key={o[0]} value={o[0]}>{o[1]}</option>
                                        for o in options
                                    ]}
                                </select>
                            </label>
                            <label className="field">
                                {qty_label}
                                <input
                                    name="qty"
                                    inputMode="decimal"
                                    value={qty}
                                    onInput={lambda (e: any) { qty = e.target.value; }}
                                />
                            </label>
                        </div>
                        <ErrorBox message={use_problem} />
                        <button className="btn primary" type="submit" disabled={adding}>
                            {"Adding…" if adding else "Add to recipe"}
                        </button>
                        {<p className="muted small">Your larder is empty: <Link
                                to="/larder"
                            >add ingredients</Link> first.</p>
                            if kind == "ingredient" and len(ingredients) == 0
                            else None}
                    </form>
                </section>
                <section className="card">
                    <h2>Steps</h2>
                    {<p className="muted">No steps yet. Use “Edit details” to write them.</p>
                        if len(r.steps) == 0
                        else None}
                    <ol className="steps">
                        {[<li key={n}>{s}</li> for (n, s) in enumerate(r.steps)]}
                    </ol>
                </section>
            </div>
            <div className="stack">
                <section className="card">
                    <h2>Allergens</h2>
                    {<p className="muted">No allergens, however deep it goes.</p>
                        if len(r.allergens) == 0
                        else None}
                    {[
                        <div key={a.name} className="allergen-block">
                            <div className="row">
                                <span className="chip allergen">{a.name}</span>
                                <span className="muted small">
                                    {"Brought in by "
                                        + ", ".join(
                                            [("this recipe's " + d) for d in a.direct] + [
                                                ("the recipe " + v)
                                                for v in a.via
                                            ],
                                        )}
                                </span>
                            </div>
                            <ul className="path">{[<li key={p}>{p}</li> for p in a.paths]}</ul>
                        </div>
                        for a in r.allergens
                    ]}
                </section>
                <section className="card stack">
                    <h2>✨ Allergen substitutes</h2>
                    {<p className="muted">Nothing to substitute: this recipe has no allergens.</p>
                        if len(r.allergens) == 0
                        else <>
                            <p
                                className="muted small"
                            >Pick an allergen and AI suggests swaps for the ingredients that bring it in.</p>
                            <div className="row">
                                <select
                                    name="avoid"
                                    aria-label="Allergen to avoid"
                                    style={{"flex": "1"}}
                                    value={avoid}
                                    disabled={asking}
                                    onChange={lambda (e: any) {
                                        avoid = e.target.value;
                                        swaps = None;
                                        swap_problem = "";
                                    }}
                                >
                                    <option value="">Choose an allergen…</option>
                                    {[
                                        <option key={a.name} value={a.name}>{a.name}</option>
                                        for a in r.allergens
                                    ]}
                                </select>
                                <button
                                    className="btn ai"
                                    disabled={asking or avoid == ""}
                                    onClick={ask_swaps}
                                >{"Asking…" if asking else "Suggest substitutes"}</button>
                            </div>
                            {<Spinner label="AI is thinking of substitutes…" /> if asking else None}
                            <ErrorBox
                                message={swap_problem}
                                onRetry={ask_swaps if avoid != "" else None}
                            />
                            {[
                                <div key={str(n)} className="suggestion">
                                    <div className="row">
                                        <strong>{sug.ingredient}</strong>
                                        <span className="muted">→</span>
                                        <strong style={{"color": "var(--accent)"}}>
                                            {sug.substitute}
                                        </strong>
                                    </div>
                                    {<div className="path">in {sug.via}</div>
                                        if sug.via != ""
                                        else None}
                                    <div className="small">{sug.reason}</div>
                                </div>
                                for (n, sug) in enumerate(
                                    swaps.suggestions if swaps is not None else []
                                )
                            ]}
                        </>}
                </section>
                <section className="card">
                    <h2>Used in</h2>
                    {<p className="muted">No recipe uses this one yet.</p>
                        if len(r.used_in) == 0
                        else None}
                    <ul className="list">
                        {[
                            <li key={u.id} className="list-row">
                                <div className="grow">
                                    <div className="title">
                                        <Link to={"/recipe/" + u.id}>{u.name}</Link>
                                    </div>
                                    <div className="path">{u.path}</div>
                                </div>
                                <span className={"chip plain" if u.direct else "chip"}>
                                    {"directly" if u.direct else "indirectly"}
                                </span>
                            </li>
                            for u in r.used_in
                        ]}
                    </ul>
                </section>
            </div>
        </div>
    </div>;
}
