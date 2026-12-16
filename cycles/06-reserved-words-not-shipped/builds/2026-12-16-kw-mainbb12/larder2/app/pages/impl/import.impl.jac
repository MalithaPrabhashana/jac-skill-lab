impl copy_item(
    it: DraftItem, name: str, qty: float, unit: str, price: float, allergens: list[str]
) -> DraftItem {
    return DraftItem(
        name=name,
        qty=qty,
        unit=unit,
        kind=it.kind,
        match_id=it.match_id,
        price=price,
        allergens=allergens,
    );
}

impl page -> JsxPage {
    has text: str = "";
    has reading: bool = False;
    has error: str = "";
    has ready: bool = False;
    has name: str = "";
    has servings: str = "4";
    has steps: str = "";
    has items: list[DraftItem] = [];
    has saving: bool = False;
    has save_error: str = "";
    has pass_no: int = 0;

    async def read {
        if text.strip() == "" {
            error = "Paste a recipe first.";
            return;
        }
        reading = True;
        error = "";
        save_error = "";
        try {
            out = await read_pasted(text);
            if out.ok and out.draft is not None {
                d = out.draft;
                name = d.name;
                servings = str(d.servings);
                steps = "\n".join(d.steps);
                items = d.items;
                pass_no = pass_no + 1;
                ready = True;
            } else {
                error = out.error;
            }
        } except RemoteError as e {
            error = "Couldn't reach Larder: " + (e.detail or "the request failed") + ".";
        }
        reading = False;
    }

    async def submit(e: any) {
        e.preventDefault();
        await read();
    }

    def change(n: int, it: DraftItem) {
        items = [it if k == n else x for (k, x) in enumerate(items)];
    }

    def drop(n: int) {
        items = [x for (k, x) in enumerate(items) if k != n];
    }

    def number(v: str) -> float {
        if v.strip() == "" {
            return 0.0;
        }
        return float(v);
    }

    async def save {
        n = int(servings) if servings.strip().isdigit() else 0;
        if name.strip() == "" {
            save_error = "Give the recipe a name.";
            return;
        }
        if n < 1 {
            save_error = "Servings must be a whole number of 1 or more.";
            return;
        }
        bad = [it for it in items if not (it.qty > 0) or it.name.strip() == ""];
        if len(bad) > 0 {
            save_error = "Every item needs a name and a quantity more than 0.";
            return;
        }
        saving = True;
        save_error = "";
        try {
            made = await save_draft(
                Draft(name=name, servings=n, steps=steps.split("\n"), items=items)
            );
            navigate("/recipe/" + made.id);
        } except RemoteError as err {
            save_error = err.detail or "Saving failed. Try again.";
        }
        saving = False;
    }

    def start_over {
        ready = False;
        items = [];
        save_error = "";
        error = "";
    }

    news = len([it for it in items if it.kind == "ingredient" and it.match_id == ""]);

    return <section>
        <div className="page-head">
            <div>
                <h1>Import a recipe</h1>
                <p
                >Paste a recipe as plain text. The AI reads it, matches what's already in your larder, and you check it before it's saved.</p>
            </div>
        </div>
        {<form className="card stack" onSubmit={submit}>
            <label className="field">
                    Recipe text
                    <textarea
                    rows={12}
                    value={text}
                    disabled={reading}
                    placeholder={SAMPLE}
                    onInput={lambda (e: any) { text = e.target.value; }}
                /></label>
            {<Loading text="The AI is reading your recipe…" /> if reading else None}
            <ErrorNote message={error} onRetry={read if text.strip() != "" else None} />
            <div className="row">
                <button type="submit" className="primary" disabled={reading}>
                    {"Reading…" if reading else "Read with AI"}
                </button>
                <button
                    type="button"
                    disabled={reading}
                    onClick={lambda {
                        text = SAMPLE;
                        error = "";
                    }}
                >Use an example</button>
            </div>
        </form>
            if not ready
            else <div>
                <div className="card notice info" style={{"display": "block"}}>
                    Check the draft below. {f"{len(items)} item(s), {news} new to your larder."
                        if len(items) > 0
                        else ""} Nothing is saved until you press Save recipe.
                </div>
                <div className="card stack" key={str(pass_no)}>
                    <div className="row" style={{"alignItems": "flex-end"}}>
                        <label className="field" style={{"flex": "2 1 220px"}}>
                            Name
                            <input
                                value={name}
                                onInput={lambda (e: any) { name = e.target.value; }}
                            /></label>
                        <label className="field" style={{"flex": "0 1 110px"}}>
                            Servings
                            <input
                                type="number"
                                min="1"
                                step="1"
                                value={servings}
                                onInput={lambda (e: any) { servings = e.target.value; }}
                            /></label>
                    </div>
                    <h2>Ingredients</h2>
                    {<p className="muted small">No items. Go back and read it again.</p>
                        if len(items) == 0
                        else <div className="table-wrap">
                            <table>
                                <thead>
                                    <tr>
                                        <th>Item</th>
                                        <th>Quantity</th>
                                        <th>Price per unit</th>
                                        <th>Allergens</th>
                                        <th />
                                    </tr>
                                </thead>
                                <tbody>
                                    {[
                                        <tr key={str(n) + it.match_id + it.kind}>
                                            <td style={{"minWidth": "160px"}}>
                                                {<input
                                                    defaultValue={it.name}
                                                    aria-label="Ingredient name"
                                                    onChange={lambda (e: any) { change(n, copy_item(it, e.target.value, it.qty, it.unit, it.price, it.allergens)); }}
                                                />
                                                    if it.match_id == ""
                                                    else <strong>{it.name}</strong>}
                                                <div>
                                                    {<span className="tag good">new</span>
                                                        if it.match_id == ""
                                                        else (
                                                            <span
                                                                className="tag plain"
                                                            >your recipe</span>
                                                                if it.kind == "recipe"
                                                                else <span
                                                                    className="tag plain"
                                                                >in larder</span>
                                                        )}
                                                </div>
                                            </td>
                                            <td>
                                                <span
                                                    className="row"
                                                    style={{"flexWrap": "nowrap"}}
                                                >
                                                    <input
                                                        type="number"
                                                        min="0"
                                                        step="any"
                                                        style={{"width": "5.5rem"}}
                                                        aria-label={"Quantity of " + it.name}
                                                        defaultValue={qty(it.qty)}
                                                        onChange={lambda (e: any) { change(n, copy_item(it, it.name, number(e.target.value), it.unit, it.price, it.allergens)); }}
                                                    />
                                                    {<select
                                                        value={it.unit}
                                                        aria-label={"Unit of " + it.name}
                                                        onChange={lambda (e: any) { change(n, copy_item(it, it.name, it.qty, e.target.value, it.price, it.allergens)); }}
                                                    >
                                                        <option value="g">g</option>
                                                        <option value="ml">ml</option>
                                                        <option value="piece">piece</option>
                                                    </select>
                                                        if it.match_id == ""
                                                        else <span className="muted">
                                                            {it.unit}
                                                        </span>}
                                                </span>
                                            </td>
                                            <td>
                                                {<input
                                                    type="number"
                                                    min="0"
                                                    step="any"
                                                    style={{"width": "6rem"}}
                                                    aria-label={"Price of " + it.name}
                                                    defaultValue={str(it.price)}
                                                    onChange={lambda (e: any) { change(n, copy_item(it, it.name, it.qty, it.unit, number(e.target.value), it.allergens)); }}
                                                />
                                                    if it.match_id == ""
                                                    else <span className="muted">
                                                        {unit_price(it.price)}
                                                    </span>}
                                            </td>
                                            <td style={{"minWidth": "180px"}}>
                                                {<AllergenPicker
                                                    chosen={it.allergens}
                                                    onChange={lambda (v: list[str]) { change(n, copy_item(it, it.name, it.qty, it.unit, it.price, v)); }}
                                                />
                                                    if it.match_id == ""
                                                    else <AllergenTags
                                                        allergens={it.allergens}
                                                        none_text="none"
                                                    />}
                                            </td>
                                            <td className="num">
                                                <button
                                                    className="link danger"
                                                    aria-label={"Remove " + it.name}
                                                    onClick={lambda { drop(n); }}
                                                >✕</button>
                                            </td>
                                        </tr>
                                        for (n, it) in enumerate(items)
                                    ]}
                                </tbody>
                            </table>
                        </div>}
                    <label className="field">
                        Steps, one per line
                        <textarea
                            rows={8}
                            value={steps}
                            onInput={lambda (e: any) { steps = e.target.value; }}
                        /></label>
                    {<div className="notice error" role="alert">{save_error}</div>
                        if save_error != ""
                        else None}
                    <div className="row">
                        <button className="primary" onClick={save} disabled={saving}>
                            {"Saving…" if saving else "Save recipe"}
                        </button>
                        <button onClick={start_over} disabled={saving}>Back to the text</button>
                    </div>
                </div>
            </div>}
    </section>;
}
