impl num_text(x: float) -> str {
    return f"{x:.4f}".rstrip("0").rstrip(".");
}

impl page -> JsxPage {
    has text: str = "";
    has phase: str = "paste";
    has ai_error: str = "";
    has name: str = "";
    has servings: str = "4";
    has steps: str = "";
    has rows: list[Row] = [];
    has save_error: str = "";
    has saving: bool = False;

    async def read {
        ai_error = "";
        if text.strip() == "" {
            ai_error = "Paste a recipe first.";
            return;
        }
        phase = "reading";
        try {
            d: RecipeDraft = await draft_from_text(text);
            name = d.name;
            servings = str(d.servings);
            steps = "\n".join(d.steps);
            rows = [
                Row(
                    kind=it.kind,
                    name=it.name,
                    qty=num_text(it.qty),
                    unit=it.unit,
                    match_id=it.match_id,
                    price=num_text(it.price),
                    allergens=it.allergens,
                )
                for it in d.items
            ];
            save_error = "";
            phase = "review";
        } except RemoteError as e {
            ai_error = e.detail or "The AI couldn't answer just now.";
            phase = "paste";
        }
    }

    async def submit(e: any) {
        e.preventDefault();
        await read();
    }

    def put(n: int, row: Row) {
        rows = rows[:n] + [row] + rows[n + 1:];
    }

    def set_name(n: int, v: str) {
        r = rows[n];
        put(
            n,
            Row(
                kind=r.kind,
                name=v,
                qty=r.qty,
                unit=r.unit,
                match_id=r.match_id,
                price=r.price,
                allergens=r.allergens,
            ),
        );
    }

    def set_qty(n: int, v: str) {
        r = rows[n];
        put(
            n,
            Row(
                kind=r.kind,
                name=r.name,
                qty=v,
                unit=r.unit,
                match_id=r.match_id,
                price=r.price,
                allergens=r.allergens,
            ),
        );
    }

    def set_unit(n: int, v: str) {
        r = rows[n];
        put(
            n,
            Row(
                kind=r.kind,
                name=r.name,
                qty=r.qty,
                unit=v,
                match_id=r.match_id,
                price=r.price,
                allergens=r.allergens,
            ),
        );
    }

    def set_price(n: int, v: str) {
        r = rows[n];
        put(
            n,
            Row(
                kind=r.kind,
                name=r.name,
                qty=r.qty,
                unit=r.unit,
                match_id=r.match_id,
                price=v,
                allergens=r.allergens,
            ),
        );
    }

    def flip_allergen(n: int, a: str) {
        r = rows[n];
        picked = [x for x in r.allergens if x != a] if a in r.allergens else r.allergens + [a];
        put(
            n,
            Row(
                kind=r.kind,
                name=r.name,
                qty=r.qty,
                unit=r.unit,
                match_id=r.match_id,
                price=r.price,
                allergens=picked,
            ),
        );
    }

    def drop(n: int) {
        rows = rows[:n] + rows[n + 1:];
    }

    async def save {
        save_error = "";
        count = 0;
        try {
            count = int(servings.strip());
        } except ValueError {
            save_error = "Servings is a whole number, such as 4.";
            return;
        }
        items: list[DraftItem] = [];
        for r in rows {
            q = 0.0;
            p = 0.0;
            try {
                q = float(r.qty.strip());
                p = float(r.price.strip() or "0");
            } except ValueError {
                save_error = f"Check the numbers for {r.name}.";
                return;
            }
            items = items + [
                DraftItem(
                    kind=r.kind,
                    name=r.name,
                    qty=q,
                    unit=r.unit,
                    match_id=r.match_id,
                    price=p,
                    allergens=r.allergens,
                ),
            ];
        }
        saving = True;
        try {
            made = await save_draft(
                RecipeDraft(name=name, servings=count, steps=steps.split("\n"), items=items)
            );
            navigate("/recipe/" + made);
        } except RemoteError as err {
            save_error = err.detail;
        }
        saving = False;
    }

    def start_over {
        phase = "paste";
        rows = [];
        save_error = "";
    }

    new_count = len([r for r in rows if r.kind == "ingredient" and r.match_id == ""]);
    if phase == "review" {
        return <section className="page">
            <div className="page-head">
                <div>
                    <h1>Check the recipe</h1>
                    <p
                        className="muted"
                    >AI read your recipe. Correct anything it got wrong, then save it.</p>
                </div>
                <button className="ghost" onClick={start_over}>← Back to the text</button>
            </div>
            <div className="card stack">
                <div className="row2">
                    <label className="field">
                        <span>Name</span>
                        <input
                            name="name"
                            value={name}
                            onInput={lambda (e: any) { name = e.target.value; }}
                        />
                    </label>
                    <label className="field">
                        <span>Servings it makes</span>
                        <input
                            name="servings"
                            inputMode="numeric"
                            value={servings}
                            onInput={lambda (e: any) { servings = e.target.value; }}
                        />
                    </label>
                </div>
            </div>
            <div className="card stack">
                <div className="row-between">
                    <h2>What it uses</h2>
                    <span className="muted small">
                        {f"{len(rows) - new_count} from your larder · {new_count} new"
                            if new_count > 0
                            else "All from your larder"}
                    </span>
                </div>
                {<p className="muted">Nothing left. Go back and read the text again.</p>
                    if len(rows) == 0
                    else None}
                <ul className="list draft">
                    {[
                        <li key={str(n) + r.name} className="draft-row">
                            <div className="draft-main">
                                {<span className="badge ok">Your recipe</span>
                                    if r.kind == "recipe"
                                    else (
                                        <span className="badge ok">In larder</span>
                                            if r.match_id != ""
                                            else <span className="badge new">New</span>
                                    )}
                                {<input
                                    aria-label="Ingredient name"
                                    value={r.name}
                                    onInput={lambda (e: any) { set_name(n, e.target.value); }}
                                />
                                    if r.kind == "ingredient" and r.match_id == ""
                                    else <strong>{r.name}</strong>}
                            </div>
                            <div className="draft-qty">
                                <input
                                    aria-label={"Quantity of " + r.name}
                                    inputMode="decimal"
                                    value={r.qty}
                                    onInput={lambda (e: any) { set_qty(n, e.target.value); }}
                                />
                                {<select
                                    aria-label={"Unit of " + r.name}
                                    value={r.unit}
                                    onChange={lambda (e: any) { set_unit(n, e.target.value); }}
                                >{[<option key={u} value={u}>{u}</option> for u in UNITS]}</select>
                                    if r.kind == "ingredient" and r.match_id == ""
                                    else <span className="muted">{r.unit}</span>}
                                <button
                                    className="ghost small danger"
                                    aria-label={"Drop " + r.name}
                                    onClick={lambda { drop(n); }}
                                >Drop</button>
                            </div>
                            {<div className="draft-new">
                                <label className="field inline">
                                    <span>{"Price per " + r.unit}</span>
                                    <input
                                        aria-label={"Price per unit of " + r.name}
                                        inputMode="decimal"
                                        value={r.price}
                                        onInput={lambda (e: any) { set_price(n, e.target.value); }}
                                    />
                                </label>
                                <div className="chips">
                                    {[
                                        <label
                                            key={a}
                                            className={"chip-check" + (" on" if a in r.allergens else "")}
                                        >
                                            <input
                                                type="checkbox"
                                                checked={a in r.allergens}
                                                onChange={lambda { flip_allergen(n, a); }}
                                            />
                                            {a}
                                        </label>
                                        for a in ALLERGENS
                                    ]}
                                </div>
                            </div>
                                if r.kind == "ingredient" and r.match_id == ""
                                else None}
                        </li>
                        for (n, r) in enumerate(rows)
                    ]}
                </ul>
                {<p
                    className="hint"
                >New ingredients are added to your larder with the price and allergens shown. AI guessed them: check them.</p>
                    if new_count > 0
                    else None}
            </div>
            <div className="card stack">
                <label className="field">
                    <span>Steps, one per line</span>
                    <textarea
                        name="steps"
                        rows={8}
                        value={steps}
                        onInput={lambda (e: any) { steps = e.target.value; }}
                    />
                </label>
            </div>
            {<div className="alert error" role="alert">
                <span>{save_error}</span>
                <button className="small" onClick={save}>Retry</button>
            </div>
                if save_error != ""
                else None}
            <div className="actions">
                <button className="primary" onClick={save} disabled={saving or len(rows) == 0}>
                    {"Saving…" if saving else "Save recipe"}
                </button>
                <button className="ghost" onClick={start_over}>Discard</button>
            </div>
        </section>;
    }
    reading = phase == "reading";
    return <section className="page">
        <div className="page-head">
            <div>
                <h1>Import a recipe</h1>
                <p
                    className="muted"
                >Paste a recipe as plain text. AI turns it into a recipe you can check before it's saved.</p>
            </div>
        </div>
        <form className="card stack" onSubmit={submit} aria-label="Paste a recipe">
            <label className="field">
                <span>Recipe text</span>
                <textarea
                    name="text"
                    rows={14}
                    value={text}
                    disabled={reading}
                    placeholder="Title, ingredients with amounts, and the method…"
                    onInput={lambda (e: any) { text = e.target.value; }}
                />
            </label>
            {<div className="alert error" role="alert">
                <span>{ai_error}</span>
                <button type="button" className="small" onClick={read}>Retry</button>
            </div>
                if ai_error != ""
                else None}
            {<p className="alert warn" role="status" aria-live="polite">
                <span><span
                        className="spinner"
                        aria-hidden="true"
                    ></span> AI is reading your recipe…</span>
            </p>
                if reading
                else None}
            <div className="actions">
                <button className="primary" type="submit" disabled={reading}>
                    {"Reading…" if reading else "Read with AI"}
                </button>
                {<button
                    type="button"
                    className="ghost"
                    onClick={lambda { text = EXAMPLE; }}
                >Use an example</button>
                    if text == "" and not reading
                    else None}
            </div>
            <p className="hint">It matches ingredients already in your <Link
                    to="/larder"
                >larder</Link> and your own recipes, and suggests new ones for the rest.</p>
        </form>
    </section>;
}
