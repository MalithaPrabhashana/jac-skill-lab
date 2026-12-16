impl page -> JsxPage {
    has text: str = "";
    has reading: bool = False;
    has read_error: str = "";
    has draft: Draft | None = None;
    has name: str = "";
    has servings: str = "";
    has steps: str = "";
    has lines: list[DraftLine] = [];
    has saving: bool = False;
    has save_error: str = "";

    async def read {
        if text.strip() == "" {
            read_error = "Paste a recipe first.";
            return;
        }
        reading = True;
        read_error = "";
        save_error = "";
        try {
            got = await parse_recipe(text);
            draft = got;
            name = got.name;
            servings = str(got.servings);
            steps = "\n".join(got.steps);
            lines = got.lines;
        } except RemoteError as e {
            read_error = problem(e);
        }
        reading = False;
    }

    async def submit_read(e: any) {
        e.preventDefault();
        await read();
    }

    def change(n: int, line: DraftLine) {
        lines = lines[:n] + [line] + lines[n + 1:];
    }

    def set_qty(n: int, value: str) {
        l = lines[n];
        amount: float = parseFloat(value);
        change(
            n,
            DraftLine(
                kind=l.kind,
                name=l.name,
                qty=(0.0 if isNaN(amount) else amount),
                unit=l.unit,
                existing_id=l.existing_id,
                price=l.price,
                allergens=l.allergens,
            ),
        );
    }

    def set_name(n: int, value: str) {
        l = lines[n];
        change(
            n,
            DraftLine(
                kind=l.kind,
                name=value,
                qty=l.qty,
                unit=l.unit,
                existing_id=l.existing_id,
                price=l.price,
                allergens=l.allergens,
            ),
        );
    }

    def set_unit(n: int, value: str) {
        l = lines[n];
        change(
            n,
            DraftLine(
                kind=l.kind,
                name=l.name,
                qty=l.qty,
                unit=value,
                existing_id=l.existing_id,
                price=l.price,
                allergens=l.allergens,
            ),
        );
    }

    def set_price(n: int, value: str) {
        l = lines[n];
        amount: float = parseFloat(value);
        change(
            n,
            DraftLine(
                kind=l.kind,
                name=l.name,
                qty=l.qty,
                unit=l.unit,
                existing_id=l.existing_id,
                price=(0.0 if isNaN(amount) else amount),
                allergens=l.allergens,
            ),
        );
    }

    def flip_allergen(n: int, a: str) {
        l = lines[n];
        now = [x for x in l.allergens if x != a] if a in l.allergens else l.allergens + [a];
        change(
            n,
            DraftLine(
                kind=l.kind,
                name=l.name,
                qty=l.qty,
                unit=l.unit,
                existing_id=l.existing_id,
                price=l.price,
                allergens=now,
            ),
        );
    }

    def drop(n: int) {
        lines = lines[:n] + lines[n + 1:];
    }

    async def save {
        count: int = parseInt(servings);
        if name.strip() == "" {
            save_error = "Give the recipe a name.";
            return;
        }
        if isNaN(count) or count < 1 {
            save_error = "Servings must be a whole number, 1 or more.";
            return;
        }
        for l in lines {
            if l.qty <= 0 {
                save_error = f"Give {l.name} a quantity more than zero.";
                return;
            }
            if l.name.strip() == "" {
                save_error = "Every ingredient needs a name.";
                return;
            }
        }
        saving = True;
        save_error = "";
        try {
            made = await save_draft(
                Draft(name=name, servings=count, steps=steps.split("\n"), lines=lines)
            );
            navigate("/recipe/" + made.id);
        } except RemoteError as e {
            save_error = problem(e);
        }
        saving = False;
    }

    def start_over {
        draft = None;
        lines = [];
        save_error = "";
    }

    new_count = len([l for l in lines if l.existing_id == "" and l.kind == "ingredient"]);

    return <div className="stack-lg">
        <div className="page-head">
            <div>
                <h1>Import a recipe with AI</h1>
                <p
                    className="muted"
                >Paste a recipe as plain text. AI reads it, matches what is already in your larder, and you check it before it is saved.</p>
            </div>
        </div>
        {<form className="card stack" onSubmit={submit_read}>
            <label className="field">
                <span>Recipe text</span>
                <textarea
                    rows={14}
                    value={text}
                    disabled={reading}
                    placeholder="Pancakes (serves 4)\n\n200 g plain flour\n2 eggs\n300 ml milk\n1 tbsp butter\n\n1. Whisk the flour, eggs and milk.\n2. Fry in butter."
                    onInput={lambda (e: any) { text = e.target.value; }}
                />
            </label>
            {<Spinner label="AI is reading the recipe… this can take up to a minute." />
                if reading
                else None}
            <ErrorBox message={read_error} onRetry={read} />
            <div className="row">
                <button className="btn primary" type="submit" disabled={reading}>
                    {("Reading…" if reading else "✨ Read with AI")}
                </button>
            </div>
        </form>
            if draft is None
            else <div className="stack-lg">
                <div className="note">Check what AI found. Ingredients marked <b
                    >new</b> will be added to your larder with the price and allergens shown; change anything before saving.</div>
                <section className="card stack">
                    <h2>The recipe</h2>
                    <div className="grid-2">
                        <label className="field">
                            <span>Name</span>
                            <input
                                value={name}
                                onInput={lambda (e: any) { name = e.target.value; }}
                            />
                        </label>
                        <label className="field">
                            <span>Servings it makes</span>
                            <input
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
                            value={steps}
                            onInput={lambda (e: any) { steps = e.target.value; }}
                        />
                    </label>
                </section>
                <section className="card stack">
                    <div className="row spread">
                        <h2>What it uses</h2>
                        <span className="muted">{len(lines)} item{(
                                "" if len(lines) == 1 else "s"
                            )}, {new_count} new to your larder</span>
                    </div>
                    {<p
                        className="empty"
                    >AI found nothing it uses. Start over, or save and add uses on the recipe's page.</p>
                        if len(lines) == 0
                        else <div className="stack">
                            {[
                                <div key={str(n) + l.name} className="list-item draft-line">
                                    <div className="stack" style={{"gap": "0.4rem", "flex": "1"}}>
                                        <div className="row">
                                            <span className={"kind " + l.kind}>{l.kind}</span>
                                            {(
                                                <span className="chip">in your larder</span>
                                                    if l.kind == "ingredient"
                                                    else <span className="chip">your recipe</span>
                                            )
                                                if l.existing_id != ""
                                                else <span className="chip a-egg">new</span>}
                                            {<input
                                                className="grow"
                                                value={l.name}
                                                aria-label="Name"
                                                onInput={lambda (e: any) { set_name(n, e.target.value); }}
                                            />
                                                if l.existing_id == ""
                                                else <span className="strong">{l.name}</span>}
                                        </div>
                                        <div className="row">
                                            <label className="row" style={{"gap": "0.3rem"}}>
                                                <input
                                                    className="qty"
                                                    value={qty_text(l.qty)}
                                                    inputMode="decimal"
                                                    aria-label="Quantity"
                                                    onChange={lambda (e: any) { set_qty(n, e.target.value); }}
                                                />
                                                {<select
                                                    className="unit"
                                                    value={l.unit}
                                                    aria-label="Unit"
                                                    onChange={lambda (e: any) { set_unit(n, e.target.value); }}
                                                >
                                                    {[
                                                        <option key={u} value={u}>{u}</option>
                                                        for u in UNIT_NAMES
                                                    ]}
                                                </select>
                                                    if l.existing_id == ""
                                                        and l.kind == "ingredient"
                                                    else <span className="muted">{l.unit}</span>}
                                            </label>
                                            {<label className="row" style={{"gap": "0.3rem"}}>
                                                <span className="muted">$ per {l.unit}</span>
                                                <input
                                                    className="qty"
                                                    value={str(l.price)}
                                                    inputMode="decimal"
                                                    aria-label="Price per unit"
                                                    onChange={lambda (e: any) { set_price(n, e.target.value); }}
                                                />
                                            </label>
                                                if l.existing_id == "" and l.kind == "ingredient"
                                                else (
                                                    <span className="muted">{unit_price(
                                                            l.price
                                                        )} per {l.unit}</span>
                                                        if l.kind == "ingredient"
                                                        else None
                                                )}
                                        </div>
                                        {<div className="checks">
                                            {[
                                                <label
                                                    key={a}
                                                    className={"check small" + (" on" if a in l.allergens else "")}
                                                >
                                                    <input
                                                        type="checkbox"
                                                        checked={a in l.allergens}
                                                        onChange={lambda { flip_allergen(n, a); }}
                                                    />
                                                    {a}
                                                </label>
                                                for a in ALLERGEN_NAMES
                                            ]}
                                        </div>
                                            if l.existing_id == "" and l.kind == "ingredient"
                                            else <Chips names={l.allergens} />}
                                    </div>
                                    <button
                                        className="btn small danger"
                                        onClick={lambda { drop(n); }}
                                        aria-label={"Remove " + l.name}
                                    >Remove</button>
                                </div>
                                for (n, l) in enumerate(lines)
                            ]}
                        </div>}
                </section>
                {<div className="alert" role="alert">{save_error}</div>
                    if save_error != ""
                    else None}
                <div className="row">
                    <button className="btn primary" onClick={save} disabled={saving}>
                        {("Saving…" if saving else "Save recipe")}
                    </button>
                    <button
                        className="btn ghost"
                        onClick={start_over}
                        disabled={saving}
                    >Back to the text</button>
                    <Link to="/recipes" className="btn ghost">Cancel</Link>
                </div>
            </div>}
    </div>;
}
