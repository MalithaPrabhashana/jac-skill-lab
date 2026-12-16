impl page -> JsxPage {
    has text: str = "";
    has reading: bool = False;
    has readProblem: str = "";
    has reviewing: bool = False;
    has name: str = "";
    has servings: str = "";
    has steps: str = "";
    has rows: list[Row] = [];
    has saving: bool = False;
    has saveProblem: str = "";
    has ingredientsList: list[IngredientView] = [];
    has recipesList: list[RecipeSummary] = [];

    async def read {
        if text.strip() == "" {
            readProblem = "Paste a recipe into the box first.";
            return;
        }
        reading = True;
        readProblem = "";
        try {
            reply: DraftReply = await read_pasted(text);
            if reply.error != "" or reply.draft is None {
                readProblem = reply.error or "The AI gave no recipe back.";
            } else {
                d: Draft = reply.draft;
                ingredientsList = await list_ingredients();
                recipesList = await list_recipes();
                name = d.name;
                servings = str(d.servings);
                steps = "\n".join(d.steps);
                rows = [row_of(n, it) for (n, it) in enumerate(d.items)];
                saveProblem = "";
                reviewing = True;
            }
        } except RemoteError as err {
            readProblem = f"Couldn't reach the server: {err.detail}";
        }
        reading = False;
    }

    async def submitRead(e: any) {
        e.preventDefault();
        await read();
    }

    def edit(k: int, field: str, value: str) {
        rows = [changed(r, field, value) if r.key == k else r for r in rows];
    }

    def flip(k: int, a: str) {
        rows = [with_allergen(r, a) if r.key == k else r for r in rows];
    }

    def addRow {
        top = max([r.key for r in rows] + [0]) + 1;
        rows = rows + [
            Row(
                key=top,
                original="",
                name="",
                choice="new",
                qty="",
                unit="g",
                price="0",
                allergens=[],
            ),
        ];
    }

    async def save {
        saveProblem = "";
        count = 0;
        try {
            count = int(servings.strip());
        } except Exception {
            saveProblem = "Servings must be a whole number.";
            return;
        }
        items: list[DraftItem] = [];
        for r in rows {
            q = 0.0;
            p = 0.0;
            try {
                q = float(r.qty.strip());
                p = float(r.price.strip() or "0");
            } except Exception {
                saveProblem = f"Check the numbers for {r.name or 'a new row'}.";
                return;
            }
            if r.choice.startswith("i:") {
                items.append(
                    DraftItem(
                        original=r.original,
                        name=r.name,
                        kind="ingredient",
                        target=r.choice[2:],
                        qty=q,
                        unit=r.unit,
                    ),
                );
            } elif r.choice.startswith("r:") {
                items.append(
                    DraftItem(
                        original=r.original,
                        name=r.name,
                        kind="recipe",
                        target=r.choice[2:],
                        qty=q,
                        unit="servings",
                    ),
                );
            } else {
                items.append(
                    DraftItem(
                        original=r.original,
                        name=r.name,
                        kind="new",
                        qty=q,
                        unit=r.unit,
                        price=p,
                        allergens=r.allergens,
                    ),
                );
            }
        }
        saving = True;
        try {
            made: RecipeView = await save_draft(
                Draft(name=name, servings=count, steps=steps.split("\n"), items=items)
            );
            navigate("/recipe/" + made.id);
        } except RemoteError as err {
            saveProblem = err.detail;
        }
        saving = False;
    }

    def pickFor(r: Row, value: str) {
        unit = r.unit;
        label = r.name;
        if value.startswith("i:") {
            hit = [i for i in ingredientsList if i.id == value[2:]];
            if len(hit) > 0 {
                unit = hit[0].unit;
                label = hit[0].name;
            }
        } elif value.startswith("r:") {
            found = [s for s in recipesList if s.id == value[2:]];
            if len(found) > 0 {
                unit = "servings";
                label = found[0].name;
            }
        } elif unit == "servings" {
            unit = "g";
        }
        rows = [
            Row(
                key=x.key,
                original=x.original,
                name=label,
                choice=value,
                qty=x.qty,
                unit=unit,
                price=x.price,
                allergens=x.allergens,
            )
                if x.key == r.key
                else x
            for x in rows
        ];
    }

    newCount = len([r for r in rows if r.choice == "new"]);

    if not reviewing {
        return <div>
            <div className="page-head">
                <div>
                    <h1>Import a recipe</h1>
                    <p
                        className="sub"
                    >Paste a recipe as plain text. AI reads its ingredients, quantities and steps, matches what is already in your larder, and you check it before it is saved.</p>
                </div>
            </div>
            <form className="card stack" onSubmit={submitRead}>
                <label className="field">Recipe text
                    <textarea
                        style={{"minHeight": "16rem"}}
                        value={text}
                        disabled={reading}
                        placeholder="Pancakes (serves 4)\n\n200 g plain flour\n2 eggs\n300 ml milk\n\n1. Whisk everything together.\n2. Fry in a hot pan."
                        onInput={lambda (e: any) { text = e.target.value; }}
                    /></label>
                {<Loading text="Reading your recipe with AI… this can take a few seconds." />
                    if reading
                    else None}
                <Problem
                    message={readProblem}
                    onRetry={read if text.strip() != "" and not reading else None}
                />
                <div className="row">
                    <button type="submit" className="primary" disabled={reading}>
                        {"Reading…" if reading else "Read with AI"}
                    </button>
                    {<button
                        type="button"
                        onClick={lambda {
                            text = "";
                            readProblem = "";
                        }}
                        disabled={reading}
                    >Clear</button>
                        if text != ""
                        else None}
                </div>
            </form>
        </div>;
    }

    return <div>
        <div className="page-head">
            <div>
                <h1>Review the recipe</h1>
                <p
                    className="sub"
                >Check what AI found. Nothing is saved until you press Save. {newCount} new ingredient{""
                        if newCount == 1
                        else "s"} will be added to your larder.</p>
            </div>
            <button onClick={lambda { reviewing = False; }}>Back to the text</button>
        </div>
        <div className="stack">
            <section className="card stack">
                <div className="row">
                    <label className="field" style={{"flex": "3", "minWidth": "12rem"}}>Name<input
                            value={name}
                            onInput={lambda (e: any) { name = e.target.value; }}
                        /></label>
                    <label
                        className="field"
                        style={{"flex": "1", "minWidth": "6rem"}}
                    >Servings<input
                            value={servings}
                            inputMode="numeric"
                            onInput={lambda (e: any) { servings = e.target.value; }}
                        /></label>
                </div>
                <label className="field">Steps, one per line<textarea
                        value={steps}
                        onInput={lambda (e: any) { steps = e.target.value; }}
                    /></label>
            </section>
            <section className="card">
                <div className="spread" style={{"marginBottom": "0.5rem"}}>
                    <h2 style={{"margin": 0}}>What it uses</h2>
                    <button className="small" onClick={addRow}>Add a row</button>
                </div>
                {<p className="empty">AI found no ingredients. Add rows by hand.</p>
                    if len(rows) == 0
                    else None}
                <div className="stack">
                    {[
                        <div
                            key={r.key}
                            className="card"
                            style={{"padding": "0.75rem", "boxShadow": "none"}}
                        >
                            {<div
                                className="muted"
                                style={{"fontSize": "0.8rem", "marginBottom": "0.4rem"}}
                            >From the text: “{r.original}”</div>
                                if r.original != ""
                                else None}
                            <div className="row" style={{"alignItems": "flex-end"}}>
                                <label
                                    className="field"
                                    style={{"flex": "2", "minWidth": "12rem"}}
                                >Is
                            <select
                                        value={r.choice}
                                        onChange={lambda (e: any) { pickFor(r, e.target.value); }}
                                    >
                                        <option value="new">A new ingredient</option>
                                        <optgroup label="In your larder">
                                            {[
                                                <option
                                                    key={i.id}
                                                    value={"i:" + i.id}
                                                >{i.name} ({i.unit})</option>
                                                for i in ingredientsList
                                            ]}
                                        </optgroup>
                                        <optgroup label="Your recipes">
                                            {[
                                                <option key={s.id} value={"r:" + s.id}>
                                                    {s.name}
                                                </option>
                                                for s in recipesList
                                            ]}
                                        </optgroup>
                                    </select></label>
                                {<label
                                    className="field"
                                    style={{"flex": "2", "minWidth": "10rem"}}
                                >New ingredient's name<input
                                        value={r.name}
                                        onInput={lambda (e: any) { edit(r.key, "name", e.target.value); }}
                                    /></label>
                                    if r.choice == "new"
                                    else None}
                                <label className="field" style={{"width": "6.5rem"}}>Quantity<input
                                        value={r.qty}
                                        inputMode="decimal"
                                        onInput={lambda (e: any) { edit(r.key, "qty", e.target.value); }}
                                    /></label>
                                {<label className="field" style={{"width": "6rem"}}>Unit
                            <select
                                        value={r.unit}
                                        onChange={lambda (e: any) { edit(r.key, "unit", e.target.value); }}
                                    >
                                        {[<option key={u} value={u}>{u}</option> for u in UNITS]}
                                    </select></label>
                                    if r.choice == "new"
                                    else <span
                                        className="muted"
                                        style={{"paddingBottom": "0.5rem"}}
                                    >{r.unit}</span>}
                                {<label
                                    className="field"
                                    style={{"width": "8rem"}}
                                >Price per {r.unit} ($)<input
                                        value={r.price}
                                        inputMode="decimal"
                                        onInput={lambda (e: any) { edit(r.key, "price", e.target.value); }}
                                    /></label>
                                    if r.choice == "new"
                                    else None}
                                <button
                                    className="small ghost danger"
                                    aria-label="Remove this row"
                                    onClick={lambda { rows = [x for x in rows if x.key != r.key]; }}
                                >Remove</button>
                            </div>
                            {<div className="checks" style={{"marginTop": "0.5rem"}}>
                                {[
                                    <label key={a}>
                                        <input
                                            type="checkbox"
                                            checked={a in r.allergens}
                                            onChange={lambda { flip(r.key, a); }}
                                        />
                                        {a}
                                    </label>
                                    for a in ALLERGENS
                                ]}
                            </div>
                                if r.choice == "new"
                                else None}
                        </div>
                        for r in rows
                    ]}
                </div>
            </section>
            {<div className="notice error" role="alert">{saveProblem}</div>
                if saveProblem != ""
                else None}
            <div className="row">
                <button className="primary" onClick={save} disabled={saving}>
                    {"Saving…" if saving else "Save recipe"}
                </button>
                <button
                    onClick={lambda { reviewing = False; }}
                    disabled={saving}
                >Back to the text</button>
            </div>
        </div>
    </div>;
}

impl row_of(n: int, d: DraftItem) -> Row {
    choice = "new";
    if d.kind == "ingredient" {
        choice = "i:" + d.target;
    } elif d.kind == "recipe" {
        choice = "r:" + d.target;
    }
    return Row(
        key=n,
        original=d.original,
        name=d.name,
        choice=choice,
        qty=amount(d.qty),
        unit=d.unit,
        price=str(d.price),
        allergens=d.allergens,
    );
}

impl changed(r: Row, field: str, value: str) -> Row {
    return Row(
        key=r.key,
        original=r.original,
        name=value if field == "name" else r.name,
        choice=r.choice,
        qty=value if field == "qty" else r.qty,
        unit=value if field == "unit" else r.unit,
        price=value if field == "price" else r.price,
        allergens=r.allergens,
    );
}

impl with_allergen(r: Row, a: str) -> Row {
    picked = [x for x in r.allergens if x != a] if a in r.allergens else r.allergens + [a];
    return Row(
        key=r.key,
        original=r.original,
        name=r.name,
        choice=r.choice,
        qty=r.qty,
        unit=r.unit,
        price=r.price,
        allergens=[x for x in ALLERGENS if x in picked],
    );
}
