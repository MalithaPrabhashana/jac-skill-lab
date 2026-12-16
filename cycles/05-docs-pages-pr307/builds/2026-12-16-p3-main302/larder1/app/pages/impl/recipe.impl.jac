impl page(id: str) -> JsxPage {
    has d: RecipeDetail | None = None;
    has loading: bool = True;
    has load_error: str = "";
    has ingredients: list[IngredientInfo] = [];
    has recipes: list[RecipeSummary] = [];
    has editing: bool = False;
    has name: str = "";
    has servings: str = "";
    has steps_text: str = "";
    has meta_error: str = "";
    has kind: str = "ingredient";
    has target: str = "";
    has amount: str = "";
    has use_error: str = "";
    has busy: bool = False;

    async def load {
        loading = True;
        load_error = "";
        try {
            d = await get_recipe(id);
            ingredients = await list_ingredients();
            recipes = await list_recipes();
        } except RemoteError as e {
            load_error = e.detail;
        }
        loading = False;
    }

    def start_edit {
        if d is None {
            return;
        }
        name = d.name;
        servings = str(d.servings);
        steps_text = "\n".join(d.steps);
        meta_error = "";
        editing = True;
    }

    async def save_meta(e: any) {
        e.preventDefault();
        count = parseInt(servings);
        if isNaN(count) or count < 1 {
            meta_error = "A recipe makes at least 1 serving.";
            return;
        }
        busy = True;
        meta_error = "";
        try {
            d = await save_recipe(id, name, count, steps_text.split("\n"));
            editing = False;
        } except RemoteError as err {
            meta_error = err.detail;
        }
        busy = False;
    }

    async def remove_recipe {
        if d is None {
            return;
        }
        warn = "";
        if len(d.used_in) > 0 {
            warn = f" {len(d.used_in)} other recipe(s) use it and will lose it.";
        }
        if not window.confirm(f"Delete {d.name}?{warn}") {
            return;
        }
        try {
            await delete_recipe(id);
            navigate("/recipes");
        } except RemoteError as err {
            load_error = err.detail;
        }
    }

    async def add(e: any) {
        e.preventDefault();
        q = parseFloat(amount);
        if target == "" {
            use_error = "Pick what it uses.";
            return;
        }
        if isNaN(q) or q <= 0 {
            use_error = "Enter a quantity more than 0.";
            return;
        }
        busy = True;
        use_error = "";
        try {
            d = await add_use(id, kind, target, q);
            target = "";
            amount = "";
            recipes = await list_recipes();
        } except RemoteError as err {
            use_error = err.detail;
        }
        busy = False;
    }

    async def drop(u: UseLine) {
        try {
            d = await remove_use(id, u.kind, u.id);
            use_error = "";
        } except RemoteError as err {
            use_error = err.detail;
        }
    }

    async can with [id] entry {
        editing = False;
        target = "";
        amount = "";
        use_error = "";
        await load();
    }

    if d is None {
        return <div className="page">
            {<Spinner /> if loading else None}
            <ErrorBox message={load_error} onRetry={load} />
            {<Link to="/recipes">← All recipes</Link> if load_error != "" else None}
        </div>;
    }

    picked_unit = "servings";
    if kind == "ingredient" {
        found = [i.unit for i in ingredients if i.id == target];
        picked_unit = found[0] if len(found) > 0 else "";
    }
    options = [
        <option key={i.id} value={i.id}>{f"{i.name} ({i.unit})"}</option>
        for i in ingredients
    ];
    if kind == "recipe" {
        options = [
            <option key={r.id} value={r.id}>{r.name}</option>
            for r in recipes
            if r.id != id
        ];
    }

    return <div className="page">
        <Link to="/recipes" className="small">← All recipes</Link>
        <ErrorBox message={load_error} onRetry={load} />
        {<form className="card stack" onSubmit={save_meta}>
            <h2>Change recipe</h2>
            <div className="row">
                <label className="field grow">
                    <span>Name</span>
                    <input value={name} onInput={lambda (e: any) { name = e.target.value; }} />
                </label>
                <label className="field">
                    <span>Servings</span>
                    <input
                        className="num"
                        type="number"
                        min="1"
                        step="1"
                        value={servings}
                        onInput={lambda (e: any) { servings = e.target.value; }}
                    />
                </label>
            </div>
            <label className="field">
                <span>Steps, one per line</span>
                <textarea
                    rows={8}
                    value={steps_text}
                    onInput={lambda (e: any) { steps_text = e.target.value; }}
                />
            </label>
            {<div className="error" role="alert">{meta_error}</div> if meta_error != "" else None}
            <div className="row">
                <button className="btn primary" type="submit" disabled={busy}>
                    {"Saving…" if busy else "Save"}
                </button>
                <button
                    className="btn ghost"
                    type="button"
                    onClick={lambda { editing = False; }}
                >Cancel</button>
            </div>
        </form>
            if editing
            else <div className="page-head">
                <div className="row between">
                    <h1>{d.name}</h1>
                    <div className="actions">
                        <button className="btn small" onClick={start_edit}>Edit</button>
                        <button
                            className="btn ghost small danger"
                            onClick={remove_recipe}
                        >Delete</button>
                    </div>
                </div>
                <div className="stats">
                    <div className="stat">
                        <div className="num">{money(d.cost_per_serving)}</div>
                        <div className="lbl">per serving</div>
                    </div>
                    <div className="stat">
                        <div className="num">{str(d.servings)}</div>
                        <div className="lbl">servings</div>
                    </div>
                    <div className="stat">
                        <div className="num">{money(d.total_cost)}</div>
                        <div className="lbl">whole batch</div>
                    </div>
                    <div className="stat">
                        <div className="num">{str(len(d.allergens))}</div>
                        <div className="lbl">allergens</div>
                    </div>
                </div>
            </div>}
        <div className="grid-even">
            <section className="card stack">
                <h2>What it uses</h2>
                <UsesTable uses={d.uses} onRemove={drop} />
                <form className="stack" onSubmit={add}>
                    <div className="tabs" role="tablist">
                        <button
                            type="button"
                            className={"tab" + (" on" if kind == "ingredient" else "")}
                            onClick={lambda {
                                kind = "ingredient";
                                target = "";
                            }}
                        >Ingredient</button>
                        <button
                            type="button"
                            className={"tab" + (" on" if kind == "recipe" else "")}
                            onClick={lambda {
                                kind = "recipe";
                                target = "";
                            }}
                        >Another recipe</button>
                    </div>
                    <div className="row">
                        <label className="field grow">
                            <span>{"Ingredient" if kind == "ingredient" else "Recipe"}</span>
                            <select
                                value={target}
                                onChange={lambda (e: any) { target = e.target.value; }}
                            ><option value="">Choose…</option>{options}</select>
                        </label>
                        <label className="field">
                            <span>
                                {"Quantity" + (f" ({picked_unit})" if picked_unit != "" else "")}
                            </span>
                            <input
                                className="num"
                                type="number"
                                min="0"
                                step="any"
                                value={amount}
                                onInput={lambda (e: any) { amount = e.target.value; }}
                            />
                        </label>
                        <button className="btn primary" type="submit" disabled={busy}>Add</button>
                    </div>
                    {<p className="hint">No ingredients yet: <Link
                            to="/ingredients"
                        >add some to your larder</Link>.</p>
                        if kind == "ingredient" and len(ingredients) == 0
                        else None}
                    {<div className="error" role="alert">
                        <span className="loop">{use_error}</span>
                    </div>
                        if use_error != ""
                        else None}
                </form>
            </section>
            <section className="card stack">
                <h2>Allergens</h2>
                <AllergenPanel allergens={d.allergens} />
                <h3>Substitutes, by AI</h3>
                <SubstitutePanel recipe_id={d.id} allergens={[a.allergen for a in d.allergens]} />
            </section>
            <section className="card stack">
                <h2>Steps</h2>
                {<ol className="steps">
                    {[<li key={str(i)}>{s}</li> for (i, s) in enumerate(d.steps)]}
                </ol>
                    if len(d.steps) > 0
                    else <p className="muted">No steps yet. Use Edit to write them.</p>}
            </section>
            <section className="card stack">
                <h2>Used in</h2>
                <UsedInPanel users={d.used_in} />
            </section>
        </div>
    </div>;
}
