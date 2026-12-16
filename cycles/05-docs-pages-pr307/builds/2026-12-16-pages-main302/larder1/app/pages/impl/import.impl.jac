impl to_edit(line: DraftLine, key: int) -> EditLine {
    return EditLine(
        key=key,
        name=line.name,
        qty=trim_number(line.qty),
        unit=line.unit,
        kind=line.kind,
        match_id=line.match_id,
        price=trim_number(line.price) if line.match_id == "" else "",
        allergens=list(line.allergens),
    );
}

impl changed(
    line: EditLine,
    name: str | None = None,
    qty: str | None = None,
    unit: str | None = None,
    kind: str | None = None,
    match_id: str | None = None,
    price: str | None = None,
    allergens: list[str] | None = None,
) -> EditLine {
    return EditLine(
        key=line.key,
        name=name if name is not None else line.name,
        qty=qty if qty is not None else line.qty,
        unit=unit if unit is not None else line.unit,
        kind=kind if kind is not None else line.kind,
        match_id=match_id if match_id is not None else line.match_id,
        price=price if price is not None else line.price,
        allergens=allergens if allergens is not None else line.allergens,
    );
}

impl page -> JsxPage {
    has text: str = "";
    has reading: bool = False;
    has read_error: str = "";
    has reviewing: bool = False;
    has name: str = "";
    has servings: str = "4";
    has steps: str = "";
    has lines: list[EditLine] = [];
    has next_key: int = 0;
    has choices: list[Choice] = [];
    has save_error: str = "";
    has saving: bool = False;

    async def read {
        if text.strip() == "" {
            read_error = "Paste a recipe first.";
            return;
        }
        reading = True;
        read_error = "";
        try {
            result: DraftResult = await draft_from_text(text);
            if result.ok and result.draft is not None {
                draft: RecipeDraft = result.draft;
                choices = await use_choices();
                name = draft.name;
                servings = str(draft.servings);
                steps = "\n".join(draft.steps);
                lines = [to_edit(l, i) for (i, l) in enumerate(draft.lines)];
                next_key = len(draft.lines);
                save_error = "";
                reviewing = True;
            } else {
                read_error = result.error;
            }
        } except RemoteError as problem {
            read_error = "Couldn't reach Larder's server: " + problem.detail;
        }
        reading = False;
    }

    async def submit_read(e: any) {
        e.preventDefault();
        await read();
    }

    def put(line: EditLine) {
        lines = [line if l.key == line.key else l for l in lines];
    }

    def pick_match(line: EditLine, value: str) {
        if value == "" {
            put(
                changed(
                    line,
                    kind="ingredient",
                    match_id="",
                    unit=line.unit if line.unit != "serving" else "g",
                ),
            );
            return;
        }
        found = [c for c in choices if c.kind + ":" + c.id == value];
        if len(found) > 0 {
            c = found[0];
            put(changed(line, kind=c.kind, match_id=c.id, unit=c.unit, name=c.name));
        }
    }

    def toggle_allergen(line: EditLine, a: str) {
        if a in line.allergens {
            put(changed(line, allergens=[x for x in line.allergens if x != a]));
        } else {
            put(changed(line, allergens=line.allergens + [a]));
        }
    }

    def add_line {
        lines = lines + [
            EditLine(
                key=next_key,
                name="",
                qty="",
                unit="g",
                kind="ingredient",
                match_id="",
                price="",
                allergens=[],
            ),
        ];
        next_key = next_key + 1;
    }

    def start_over {
        reviewing = False;
        lines = [];
        save_error = "";
    }

    async def save(e: any) {
        e.preventDefault();
        save_error = "";
        count = parseInt(servings);
        if isNaN(count) {
            save_error = "Enter how many servings it makes.";
            return;
        }
        out: list[DraftLine] = [];
        for l in lines {
            amount_value = parseFloat(l.qty);
            if isNaN(amount_value) or amount_value <= 0 {
                save_error = "Give "
                    + (l.name if l.name != "" else "every line")
                    + " an amount more than zero.";
                return;
            }
            cost = 0.0;
            if l.match_id == "" {
                cost = parseFloat(l.price);
                if isNaN(cost) or cost < 0 {
                    save_error = "Give the new ingredient "
                        + (l.name if l.name != "" else "")
                        + " a price per "
                        + l.unit
                        + ".";
                    return;
                }
            }
            out.append(
                DraftLine(
                    name=l.name,
                    qty=amount_value,
                    unit=l.unit,
                    kind=l.kind,
                    match_id=l.match_id,
                    price=cost,
                    allergens=l.allergens,
                ),
            );
        }
        saving = True;
        try {
            done: Outcome = await save_draft(
                RecipeDraft(name=name, servings=count, steps=steps.split("\n"), lines=out)
            );
            if done.ok {
                saving = False;
                navigate("/recipe/" + done.id);
                return;
            }
            save_error = done.error;
        } except RemoteError as problem {
            save_error = "Couldn't save: " + problem.detail;
        }
        saving = False;
    }

    ingredients = [c for c in choices if c.kind == "ingredient"];
    recipes = [c for c in choices if c.kind == "recipe"];
    new_count = len([l for l in lines if l.match_id == ""]);

    if not reviewing {
        return <div className="page">
            <header className="page-head">
                <div>
                    <h1>Import a recipe</h1>
                    <p
                        className="muted"
                    >Paste a recipe as plain text. AI reads it into ingredients, amounts and steps, matched to your larder. You review it before anything is saved.</p>
                </div>
            </header>
            <section className="card">
                <form className="stack" onSubmit={submit_read}>
                    <label className="field">
                        <span>Recipe text</span>
                        <textarea
                            rows={14}
                            value={text}
                            disabled={reading}
                            placeholder="Lemon drizzle cake (serves 8)\n\n225 g butter\n225 g caster sugar\n4 eggs\n275 g self-raising flour\n...\n\n1. Heat the oven to 180C.\n2. ..."
                            onInput={lambda (e: any) { text = e.target.value; }}
                        ></textarea>
                    </label>
                    {<Spinner label="Reading your recipe… this takes a few seconds." />
                        if reading
                        else None}
                    <ErrorNote
                        message={read_error}
                        onRetry={read if text.strip() != "" else None}
                    />
                    <div className="actions">
                        <button type="submit" className="btn btn-primary" disabled={reading}>
                            {"Reading…" if reading else "✦ Read with AI"}
                        </button>
                        <span className="muted small">
                            {str(len(text)) + " characters" if text != "" else ""}
                        </span>
                    </div>
                </form>
            </section>
        </div>;
    }

    return <div className="page">
        <header className="page-head">
            <div>
                <h1>Review the recipe</h1>
                <p className="muted">Check what AI read. Fix anything, then save. {str(new_count)
                        + " new "
                        + ("ingredient" if new_count == 1 else "ingredients")
                        + " will be added to your larder."
                        if new_count > 0
                        else "Every ingredient is already in your larder."}</p>
            </div>
            <button
                type="button"
                className="btn btn-ghost"
                onClick={start_over}
            >← Back to the text</button>
        </header>
        <form className="stack" onSubmit={save}>
            <section className="card stack">
                <div className="row-2">
                    <label className="field">
                        <span>Name</span>
                        <input value={name} onInput={lambda (e: any) { name = e.target.value; }} />
                    </label>
                    <label className="field">
                        <span>Servings it makes</span>
                        <input
                            type="number"
                            min="1"
                            value={servings}
                            onInput={lambda (e: any) { servings = e.target.value; }}
                        />
                    </label>
                </div>
            </section>
            <section className="card" aria-labelledby="lines-title">
                <h2 id="lines-title">What it uses</h2>
                <div>
                    {[
                        <div key={str(l.key)} className="draft-item">
                            <label className="field">
                                <span>{"Ingredient" if l.kind == "ingredient" else "Recipe"}</span>
                                <input
                                    value={l.name}
                                    disabled={l.match_id != ""}
                                    onInput={lambda (e: any) { put(changed(l, name=e.target.value)); }}
                                />
                            </label>
                            <label className="field">
                                <span>
                                    {"Servings"
                                        if l.unit == "serving"
                                        else "Amount (" + l.unit + ")"}
                                </span>
                                <input
                                    inputMode="decimal"
                                    value={l.qty}
                                    onInput={lambda (e: any) { put(changed(l, qty=e.target.value)); }}
                                />
                            </label>
                            <label className="field">
                                <span>In your larder</span>
                                <select
                                    value={(l.kind + ":" + l.match_id) if l.match_id != "" else ""}
                                    onChange={lambda (e: any) { pick_match(l, e.target.value); }}
                                >
                                    <option value="">New ingredient</option>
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
                                            for c in recipes
                                        ]}
                                    </optgroup>
                                </select>
                            </label>
                            <button
                                type="button"
                                className="btn btn-ghost btn-small danger"
                                style={{"marginTop": "26px"}}
                                aria-label={"Remove " + l.name}
                                onClick={lambda { lines = [x for x in lines if x.key != l.key]; }}
                            >Remove</button>
                            {<div className="draft-new">
                                <label className="field">
                                    <span>Unit</span>
                                    <select
                                        value={l.unit}
                                        onChange={lambda (e: any) { put(changed(l, unit=e.target.value)); }}
                                    >
                                        {[<option key={u} value={u}>{u}</option> for u in UNITS]}
                                    </select>
                                </label>
                                <label className="field">
                                    <span>Price per {l.unit}</span>
                                    <input
                                        inputMode="decimal"
                                        value={l.price}
                                        onInput={lambda (e: any) { put(changed(l, price=e.target.value)); }}
                                    />
                                </label>
                                <fieldset className="field">
                                    <legend>Allergens</legend>
                                    <div className="toggle-group">
                                        {[
                                            <button
                                                key={a}
                                                type="button"
                                                aria-pressed={a in l.allergens}
                                                className={"toggle chip-" + a + (" on" if a in l.allergens else "")}
                                                onClick={lambda { toggle_allergen(l, a); }}
                                            >{a}</button>
                                            for a in ALLERGENS
                                        ]}
                                    </div>
                                </fieldset>
                            </div>
                                if l.match_id == ""
                                else None}
                        </div>
                        for l in lines
                    ]}
                </div>
                <button
                    type="button"
                    className="btn btn-small"
                    style={{"marginTop": "10px"}}
                    onClick={add_line}
                >+ Add a line</button>
            </section>
            <section className="card">
                <label className="field">
                    <span>Steps, one per line</span>
                    <textarea
                        rows={8}
                        value={steps}
                        onInput={lambda (e: any) { steps = e.target.value; }}
                    ></textarea>
                </label>
            </section>
            {<p className="form-error" role="alert">{save_error}</p> if save_error != "" else None}
            <div className="actions">
                <button type="submit" className="btn btn-primary" disabled={saving}>
                    {"Saving…" if saving else "Save recipe"}
                </button>
                <button
                    type="button"
                    className="btn btn-ghost"
                    onClick={start_over}
                >Discard</button>
            </div>
        </form>
    </div>;
}
