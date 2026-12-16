impl DraftRow(row: EditRow, onRemove: Callable[[EditRow], None]) -> JsxElement {
    has unit: str = row.unit;
    has picked: list[str] = row.allergens;

    def set_unit(value: str) {
        unit = value;
        row.unit = value;
    }

    def toggle(a: str, on: bool) {
        picked = [x for x in ALLERGENS if (x in picked and x != a) or (x == a and on)];
        row.allergens = picked;
    }

    return <div class="draft-item">
        <label class="field">
            <span>
                Ingredient{" "}{<span class="badge match">in your larder</span>
                    if row.kind == "existing"
                    else (
                        <span class="badge">your recipe</span>
                            if row.kind == "recipe"
                            else <span class="badge new">new</span>
                    )}</span>
            <input
                name={"item-name-" + str(row.key)}
                value={row.name}
                readonly={row.kind != "new"}
                onInput={lambda (e: any) { row.name = e.target.value; }}
            />
        </label>
        <label class="field">
            <span>Quantity</span>
            <input
                name={"item-qty-" + str(row.key)}
                inputmode="decimal"
                value={row.qty}
                onInput={lambda (e: any) { row.qty = e.target.value; }}
            />
        </label>
        <label class="field">
            <span>Unit</span>
            {<select
                name={"item-unit-" + str(row.key)}
                value={unit}
                onChange={lambda (e: any) { set_unit(e.target.value); }}
            >{[<option value={u}>{u}</option> for u in UNITS]}</select>
                if row.kind == "new"
                else <input value={row.unit} readonly />}
        </label>
        {<div class="stack">
            <label class="field">
                <span>{"Price per " + unit}</span>
                <input
                    name={"item-price-" + str(row.key)}
                    inputmode="decimal"
                    value={row.price}
                    onInput={lambda (e: any) { row.price = e.target.value; }}
                />
            </label>
            <div class="chips-pick">
                {[
                    <label class="pick small">
                        <input
                            type="checkbox"
                            checked={a in picked}
                            onChange={lambda (e: any) { toggle(a, e.target.checked); }}
                        />
                        <span>{a}</span>
                    </label>
                    for a in ALLERGENS
                ]}
            </div>
        </div>
            if row.kind == "new"
            else <div class="chips">{[<span class="chip">{a}</span> for a in row.allergens]}</div>}
        <button
            type="button"
            class="btn small ghost danger"
            onClick={lambda { onRemove(row); }}
        >Remove</button>
    </div>;
}

impl page -> JsxPage {
    has text: str = "";
    has reading: bool = False;
    has read_error: str = "";
    has have_draft: bool = False;
    has name: str = "";
    has servings: str = "4";
    has steps: str = "";
    has rows: list[EditRow] = [];
    has save_error: str = "";
    has saving: bool = False;

    new_count = len([r for r in rows if r.kind == "new"]);

    async def read_it {
        read_error = "";
        if text.strip() == "" {
            read_error = "Paste a recipe first.";
            return;
        }
        reading = True;
        try {
            draft: RecipeDraft = await draft_from_text(text);
            name = draft.name;
            servings = str(draft.servings);
            steps = "\n".join(draft.steps);
            rows = [
                EditRow(
                    key=n,
                    name=it.name,
                    qty=qty_text(it.quantity),
                    unit=it.unit,
                    kind=it.kind,
                    match_id=it.match_id,
                    price=str(it.price),
                    allergens=it.allergens,
                )
                for (n, it) in enumerate(draft.items)
            ];
            have_draft = True;
        } except RemoteError as err {
            read_error = err.detail;
        }
        reading = False;
    }

    async def submit_text(e: any) {
        e.preventDefault();
        await read_it();
    }

    async def save(e: any) {
        e.preventDefault();
        save_error = "";
        count = parseInt(servings);
        if isNaN(count) or count < 1 {
            save_error = "Servings must be a whole number of 1 or more.";
            return;
        }
        items: list[DraftItem] = [];
        for r in rows {
            q = parseFloat(r.qty);
            p = parseFloat(r.price) if r.kind == "new" else 0.0;
            if isNaN(q) or q <= 0 {
                save_error = f"Give {r.name} a quantity more than 0.";
                return;
            }
            if isNaN(p) or p < 0 {
                save_error = f"Give {r.name} a price per unit, such as 0.01.";
                return;
            }
            items = items + [
                DraftItem(
                    name=r.name,
                    quantity=q,
                    unit=r.unit,
                    kind=r.kind,
                    match_id=r.match_id,
                    price=p,
                    allergens=r.allergens,
                ),
            ];
        }
        saving = True;
        try {
            id = await save_draft(
                RecipeDraft(name=name, servings=count, steps=steps.split("\n"), items=items)
            );
            saving = False;
            navigate("/recipe/" + id);
        } except RemoteError as err {
            save_error = err.detail;
            saving = False;
        }
    }

    return <div class="page">
        <div class="page-head">
            <h1>Paste a recipe</h1>
            <p
                class="muted"
            >Paste a recipe as plain text. AI reads it, matches ingredients to your larder and adds the new ones. You review everything before it's saved.</p>
        </div>
        <form class="card stack" onSubmit={submit_text}>
            <label class="field">
                <span>Recipe text</span>
                <textarea
                    name="recipe-text"
                    rows="9"
                    value={text}
                    placeholder="Pancakes (serves 4)\n200g plain flour\n2 eggs\n300ml milk\n\nWhisk everything into a batter. Fry ladlefuls in a hot pan."
                    onInput={lambda (e: any) { text = e.target.value; }}
                ></textarea>
            </label>
            {<Spinner label="AI is reading your recipe" /> if reading else None}
            {<ErrorNote message={read_error} onRetry={read_it} /> if read_error != "" else None}
            <div class="row">
                <button class="btn primary" type="submit" disabled={reading}>
                    {"Reading…" if reading else ("Read it again" if have_draft else "Read with AI")}
                </button>
            </div>
        </form>
        {<form class="card stack" style="margin-top: 1.25rem" onSubmit={save}>
            <div class="row between">
                <h2>Review before saving</h2>
                <span class="small muted">{len(rows)} items · {new_count} new to your larder</span>
            </div>
            <div class="row">
                <label class="field grow">
                    <span>Name</span>
                    <input
                        name="draft-name"
                        value={name}
                        onInput={lambda (e: any) { name = e.target.value; }}
                    />
                </label>
                <label class="field">
                    <span>Servings</span>
                    <input
                        name="draft-servings"
                        type="number"
                        min="1"
                        value={servings}
                        onInput={lambda (e: any) { servings = e.target.value; }}
                    />
                </label>
            </div>
            <div>
                <h3>What it uses</h3>
                <p
                    class="hint"
                >New ingredients are added to your larder with the price and allergens shown. Check them.</p>
                {[
                    <DraftRow
                        row={r}
                        onRemove={lambda (x: EditRow) { rows = [y for y in rows if y is not x]; }}
                    />
                    for r in rows
                ]}
            </div>
            <label class="field">
                <span>Steps, one per line</span>
                <textarea
                    name="draft-steps"
                    rows="7"
                    value={steps}
                    onInput={lambda (e: any) { steps = e.target.value; }}
                ></textarea>
            </label>
            {<ErrorNote message={save_error} /> if save_error != "" else None}
            <div class="row">
                <button class="btn primary" type="submit" disabled={saving}>
                    {"Saving…" if saving else "Save recipe"}
                </button>
                <button
                    class="btn ghost"
                    type="button"
                    onClick={lambda {
                        have_draft = False;
                        rows = [];
                    }}
                >Discard</button>
            </div>
        </form>
            if have_draft
            else None}
    </div>;
}
