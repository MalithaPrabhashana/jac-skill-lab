impl page -> JsxPage {
    has text: str = "";
    has reading: bool = False;
    has read_error: str = "";
    has reviewing: bool = False;
    has d_name: str = "";
    has d_servings: str = "4";
    has d_steps: str = "";
    has items: list[DraftItem] = [];
    has larder: list[IngredientView] = [];
    has saving: bool = False;
    has save_error: str = "";
    has version: int = 0;

    async def read {
        read_error = "";
        if text.strip() == "" {
            read_error = "Paste a recipe first.";
            return;
        }
        reading = True;
        try {
            got: DraftResult = await read_pasted_recipe(text);
            if got.ok and got.draft is not None {
                d: RecipeDraft = got.draft;
                larder = await list_ingredients();
                d_name = d.name;
                d_servings = str(d.servings);
                d_steps = "\n".join(d.steps);
                items = d.items;
                save_error = "";
                reviewing = True;
            } else {
                read_error = got.error;
            }
        } except RemoteError as err {
            read_error = "Couldn't reach the AI: " + err.detail;
        }
        reading = False;
    }

    async def submit(e: any) {
        e.preventDefault();
        await read();
    }

    def put(n: int, it: DraftItem) {
        items = [it if k == n else x for (k, x) in enumerate(items)];
    }

    def copy(x: DraftItem) -> DraftItem {
        return DraftItem(
            name=x.name,
            quantity=x.quantity,
            unit=x.unit,
            existing_id=x.existing_id,
            price=x.price,
            allergens=x.allergens,
        );
    }

    def set_match(n: int, x: DraftItem, chosen: str) {
        it = copy(x);
        it.existing_id = chosen;
        for i in larder {
            if i.id == chosen {
                it.name = i.name;
                it.unit = i.unit;
                it.price = i.price;
                it.allergens = i.allergens;
            }
        }
        put(n, it);
    }

    def set_name(n: int, x: DraftItem, v: str) {
        it = copy(x);
        it.name = v;
        put(n, it);
    }

    def set_quantity(n: int, x: DraftItem, v: str) {
        it = copy(x);
        q = parseFloat(v);
        it.quantity = 0.0 if isNaN(q) else float(q);
        put(n, it);
    }

    def set_unit(n: int, x: DraftItem, v: str) {
        it = copy(x);
        it.unit = v;
        put(n, it);
    }

    def set_price(n: int, x: DraftItem, v: str) {
        it = copy(x);
        p = parseFloat(v);
        it.price = 0.0 if isNaN(p) else float(p);
        put(n, it);
    }

    def flip_allergen(n: int, x: DraftItem, a: str) {
        it = copy(x);
        it.allergens = [y for y in x.allergens if y != a]
            if a in x.allergens
            else x.allergens + [a];
        put(n, it);
    }

    def drop(n: int) {
        items = [x for (k, x) in enumerate(items) if k != n];
        version = version + 1;
    }

    async def save {
        save_error = "";
        count = parseInt(d_servings);
        if isNaN(count) or count < 1 {
            save_error = "Servings must be a whole number of 1 or more.";
            return;
        }
        saving = True;
        try {
            draft = RecipeDraft(
                name=d_name, servings=int(count), steps=d_steps.split("\n"), items=items
            );
            out: Outcome = await save_draft(draft);
            if out.ok {
                navigate("/recipe/" + out.id);
            } else {
                save_error = out.error;
            }
        } except RemoteError as err {
            save_error = "Couldn't save: " + err.detail;
        }
        saving = False;
    }

    def start_over {
        reviewing = False;
        items = [];
        save_error = "";
    }

    if not reviewing {
        return <section className="page">
            <div className="page-head">
                <div>
                    <h1>Import a recipe</h1>
                    <p
                        className="muted"
                    >Paste a recipe as plain text. AI turns it into ingredients, quantities and steps, matched to your larder. You check it before anything is saved.</p>
                </div>
            </div>
            <form className="card stack" onSubmit={submit}>
                <label className="field">
                    <span>Recipe text</span>
                    <textarea
                        name="recipe-text"
                        rows={14}
                        value={text}
                        disabled={reading}
                        placeholder="Banana bread (makes 8 slices)\n3 ripe bananas\n250 g plain flour\n2 eggs\n…\nMash the bananas, then…"
                        onInput={lambda (e: any) { text = e.target.value; }}
                    ></textarea>
                </label>
                {<Spinner label="Reading your recipe with AI… this can take a little while." />
                    if reading
                    else None}
                <Problem text={read_error} retry={read if text.strip() != "" else None} />
                <div className="row end">
                    <button type="submit" className="primary" disabled={reading}>
                        {"Reading…" if reading else "Read with AI"}
                    </button>
                </div>
            </form>
        </section>;
    }

    new_count = len([x for x in items if x.existing_id == ""]);

    return <section className="page">
        <div className="page-head">
            <div>
                <h1>Review the recipe</h1>
                <p className="muted">
                    Check what AI read. {len(items) - new_count} ingredient{""
                        if len(items) - new_count == 1
                        else "s"} matched your larder; {new_count} will be added to it.
                </p>
            </div>
            <button className="secondary" onClick={start_over}>← Back to the text</button>
        </div>
        <div className="card stack">
            <div className="row">
                <label className="field">
                    <span>Name</span>
                    <input
                        name="draft-name"
                        value={d_name}
                        onInput={lambda (e: any) { d_name = e.target.value; }}
                    />
                </label>
                <label className="field narrow">
                    <span>Servings</span>
                    <input
                        name="draft-servings"
                        type="number"
                        min="1"
                        value={d_servings}
                        onInput={lambda (e: any) { d_servings = e.target.value; }}
                    />
                </label>
            </div>
        </div>
        <div className="card">
            <h2>Ingredients</h2>
            {<p className="empty">No ingredients. Go back and try the text again.</p>
                if len(items) == 0
                else None}
            <div className="draft-items">
                {[
                    <div
                        key={f"{version}-{n}"}
                        className={"draft-item" + (" new" if x.existing_id == "" else "")}
                    >
                        <div className="row">
                            <label className="field">
                                <span>In your larder</span>
                                <select
                                    value={x.existing_id}
                                    onChange={lambda (e: any) { set_match(n, x, e.target.value); }}
                                >
                                    <option value="">New ingredient</option>
                                    {[
                                        <option key={i.id} value={i.id}>{i.name} ({i.unit})</option>
                                        for i in larder
                                    ]}
                                </select>
                            </label>
                            {<label className="field">
                                <span>New ingredient's name</span>
                                <input
                                    value={x.name}
                                    onInput={lambda (e: any) { set_name(n, x, e.target.value); }}
                                />
                            </label>
                                if x.existing_id == ""
                                else None}
                            <label className="field narrow">
                                <span>Quantity ({x.unit})</span>
                                <input
                                    inputMode="decimal"
                                    defaultValue={amount(x.quantity)}
                                    onInput={lambda (e: any) { set_quantity(n, x, e.target.value); }}
                                />
                            </label>
                            <button
                                className="ghost small danger"
                                onClick={lambda { drop(n); }}
                            >Remove</button>
                        </div>
                        {<div className="row">
                            <label className="field narrow">
                                <span>Unit</span>
                                <select
                                    value={x.unit}
                                    onChange={lambda (e: any) { set_unit(n, x, e.target.value); }}
                                >{[<option key={u} value={u}>{u}</option> for u in UNITS]}</select>
                            </label>
                            <label className="field narrow">
                                <span>Price per {x.unit} ($)</span>
                                <input
                                    inputMode="decimal"
                                    defaultValue={str(round(x.price, 6))}
                                    onInput={lambda (e: any) { set_price(n, x, e.target.value); }}
                                />
                            </label>
                            <div className="field">
                                <span>Allergens</span>
                                <div className="checks">
                                    {[
                                        <label
                                            key={a}
                                            className={"check " + ("on" if a in x.allergens else "")}
                                        >
                                            <input
                                                type="checkbox"
                                                checked={a in x.allergens}
                                                onChange={lambda { flip_allergen(n, x, a); }}
                                            />
                                            {a}
                                        </label>
                                        for a in ALLERGENS
                                    ]}
                                </div>
                            </div>
                        </div>
                            if x.existing_id == ""
                            else <div className="muted small">{unit_price(
                                    x.price
                                )} per {x.unit} · <Chips
                                    items={x.allergens}
                                    empty="no allergens"
                                /></div>}
                    </div>
                    for (n, x) in enumerate(items)
                ]}
            </div>
        </div>
        <div className="card stack">
            <label className="field">
                <span>Steps, one per line</span>
                <textarea
                    name="draft-steps"
                    rows={8}
                    value={d_steps}
                    onInput={lambda (e: any) { d_steps = e.target.value; }}
                ></textarea>
            </label>
            <Problem text={save_error} />
            <div className="row end">
                <button className="secondary" onClick={start_over}>Discard</button>
                <button className="primary" onClick={save} disabled={saving}>
                    {"Saving…" if saving else "Save recipe"}
                </button>
            </div>
        </div>
    </section>;
}
