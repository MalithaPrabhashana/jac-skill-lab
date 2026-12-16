impl copy_row(r: Row) -> Row {
    return Row(
        name=r.name,
        kind=r.kind,
        qty=r.qty,
        unit=r.unit,
        match_id=r.match_id,
        price=r.price,
        allergens=list(r.allergens),
        note=r.note,
    );
}

impl page -> JsxPage {
    has text: str = "";
    has phase: str = "write";
    has error: str = "";
    has name: str = "";
    has servings: str = "4";
    has steps: str = "";
    has rows: list[Row] = [];
    has save_error: str = "";
    has saving: bool = False;
    has allergen_names: list[str] = list(ALLERGENS);

    indexes = list(range(len(rows)));
    new_count = len([r for r in rows if r.kind == "ingredient" and r.match_id == ""]);

    async def read_it {
        if len(text.strip()) < 20 {
            error = "";
            save_error = "";
            phase = "write";
            window.alert("Paste a whole recipe first: its ingredients and its steps.");
            return;
        }
        phase = "reading";
        error = "";
        try {
            reply: DraftReply = await read_pasted(text);
            if reply.ok and reply.draft is not None {
                d: Draft = reply.draft;
                name = d.name;
                servings = str(d.servings);
                steps = "\n".join(d.steps);
                rows = [
                    Row(
                        name=it.name,
                        kind=it.kind,
                        qty=qty_text(it.qty),
                        unit=it.unit,
                        match_id=it.match_id,
                        price=unit_price(it.price).replace("$", "")
                            if it.match_id == "" and it.price > 0.0
                            else "",
                        allergens=list(it.allergens),
                        note=it.note,
                    )
                    for it in d.items
                ];
                save_error = "";
                phase = "review";
            } else {
                error = reply.error;
                phase = "write";
            }
        } except RemoteError as err {
            error = "Larder could not reach the server: " + err.detail;
            phase = "write";
        }
    }

    async def submit(e: any) {
        e.preventDefault();
        await read_it();
    }

    def put(i: int, row: Row) {
        rows = [row if j == i else r for (j, r) in enumerate(rows)];
    }

    def set_qty(i: int, v: str) {
        c = copy_row(rows[i]);
        c.qty = v;
        put(i, c);
    }

    def set_name(i: int, v: str) {
        c = copy_row(rows[i]);
        c.name = v;
        put(i, c);
    }

    def set_unit(i: int, v: str) {
        c = copy_row(rows[i]);
        c.unit = v;
        put(i, c);
    }

    def set_price(i: int, v: str) {
        c = copy_row(rows[i]);
        c.price = v;
        put(i, c);
    }

    def flip_allergen(i: int, a: str) {
        c = copy_row(rows[i]);
        c.allergens = [x for x in c.allergens if x != a] if a in c.allergens else c.allergens + [a];
        put(i, c);
    }

    def drop_row(i: int) {
        rows = [r for (j, r) in enumerate(rows) if j != i];
    }

    async def save(e: any) {
        e.preventDefault();
        count = parse_number(servings);
        if name.strip() == "" {
            save_error = "Give the recipe a name.";
            return;
        }
        if count < 1.0 or count != float(int(count)) {
            save_error = "Servings must be a whole number, 1 or more.";
            return;
        }
        items: list[DraftItem] = [];
        for r in rows {
            amount = parse_number(r.qty);
            if amount <= 0.0 {
                save_error = f"Give {r.name} a quantity more than 0.";
                return;
            }
            cost = 0.0;
            if r.kind == "ingredient" and r.match_id == "" {
                cost = parse_number(r.price) if r.price.strip() != "" else 0.0;
                if cost < 0.0 {
                    save_error = f"The price of {r.name} must be a number, such as 0.004.";
                    return;
                }
            }
            items.append(
                DraftItem(
                    name=r.name,
                    kind=r.kind,
                    qty=amount,
                    unit=r.unit,
                    match_id=r.match_id,
                    price=cost,
                    allergens=list(r.allergens),
                    note=r.note,
                ),
            );
        }
        saving = True;
        save_error = "";
        try {
            result: Saved = await save_draft(
                Draft(name=name, servings=int(count), steps=steps.split("\n"), items=items)
            );
            if result.ok {
                navigate("/recipe/" + result.id);
            } else {
                save_error = result.message;
            }
        } except RemoteError as err {
            save_error = err.detail;
        }
        saving = False;
    }

    def start_over {
        phase = "write";
        rows = [];
        error = "";
        save_error = "";
    }

    return <section class="page">
        <header class="page-head">
            <div>
                <h1>Paste a recipe</h1>
                <p
                    class="muted"
                >AI reads it into ingredients, quantities and steps, matching what is already in your larder. You check it before anything is saved.</p>
            </div>
        </header>
        {<form class="card ai-box stack" onSubmit={submit} aria-label="Recipe text">
            <label class="field">
                <span>The recipe, as text</span>
                <textarea
                    name="text"
                    rows="14"
                    disabled={phase == "reading"}
                    placeholder="Pancakes (serves 4)\n200 g plain flour\n2 eggs\n300 ml milk\n\nWhisk everything into a smooth batter.\nFry ladlefuls in a hot pan."
                    value={text}
                    onInput={lambda (e: any) { text = e.target.value; }}
                ></textarea>
            </label>
            {<Spinner label="AI is reading your recipe… this can take a little while." />
                if phase == "reading"
                else None}
            {<ErrorNote message={error} retry={read_it} />
                if error != "" and phase == "write"
                else None}
            <div class="actions">
                <button type="submit" class="btn primary" disabled={phase == "reading"}>
                    {"Reading…" if phase == "reading" else "Read it with AI"}
                </button>
            </div>
        </form>
            if phase != "review"
            else <form class="card stack" onSubmit={save} aria-label="Review recipe">
                <p class="notice info">
                Check what AI read. Items marked <span class="tag match">in larder</span> or <span
                        class="tag match"
                    >recipe</span> use what you already keep; <span
                        class="tag new"
                    >new</span> ones are added to your larder when you save{", so give them a price"
                        if new_count > 0
                        else ""}.
            </p>
                <div class="row">
                    <label class="field grow">
                        <span>Name</span>
                        <input
                            name="name"
                            value={name}
                            onInput={lambda (e: any) { name = e.target.value; }}
                        />
                    </label>
                    <label class="field">
                        <span>Servings</span>
                        <input
                            name="servings"
                            inputmode="numeric"
                            value={servings}
                            onInput={lambda (e: any) { servings = e.target.value; }}
                        />
                    </label>
                </div>
                <div>
                    <h2>What it uses</h2>
                    {<p
                        class="muted"
                    >AI found nothing it uses. Save it and add uses on its page, or start over.</p>
                        if len(rows) == 0
                        else None}
                    {[
                        <div class="draft-item">
                            <label class="field">
                                <span>
                                    {"Recipe" if rows[i].kind == "recipe" else "Ingredient"}
                                    {<span
                                        class={"tag " + ("new" if rows[i].match_id == "" else "match")}
                                    >
                                        {"new"
                                            if rows[i].match_id == ""
                                            else (
                                                "recipe"
                                                    if rows[i].kind == "recipe"
                                                    else "in larder"
                                            )}
                                    </span>}
                                </span>
                                <input
                                    aria-label={"Name of item " + str(i + 1)}
                                    value={rows[i].name}
                                    readonly={rows[i].match_id != ""}
                                    onInput={lambda (e: any) { set_name(i, e.target.value); }}
                                />
                                {<span class="hint">{rows[i].note}</span>
                                    if rows[i].note != ""
                                    else None}
                            </label>
                            <label class="field">
                                <span>Quantity</span>
                                <input
                                    aria-label={"Quantity of " + rows[i].name}
                                    inputmode="decimal"
                                    value={rows[i].qty}
                                    onInput={lambda (e: any) { set_qty(i, e.target.value); }}
                                />
                            </label>
                            <label class="field">
                                <span>Unit</span>
                                {<select
                                    aria-label={"Unit of " + rows[i].name}
                                    value={rows[i].unit}
                                    onChange={lambda (e: any) { set_unit(i, e.target.value); }}
                                >{[<option value={u}>{u}</option> for u in UNITS]}</select>
                                    if rows[i].match_id == "" and rows[i].kind == "ingredient"
                                    else <input value={rows[i].unit} readonly />}
                            </label>
                            <label class="field">
                                <span>
                                    {"Price per " + rows[i].unit
                                        if rows[i].kind == "ingredient"
                                        else "Price"}
                                </span>
                                {<input
                                    aria-label={"Price per unit of " + rows[i].name}
                                    inputmode="decimal"
                                    placeholder="0.004"
                                    value={rows[i].price}
                                    onInput={lambda (e: any) { set_price(i, e.target.value); }}
                                />
                                    if rows[i].match_id == "" and rows[i].kind == "ingredient"
                                    else <input value="from your larder" readonly />}
                            </label>
                            <button
                                type="button"
                                class="btn small danger"
                                onClick={lambda { drop_row(i); }}
                            >Remove</button>
                            {<div
                                class="checks"
                                role="group"
                                aria-label={"Allergens of " + rows[i].name}
                            >
                                {[
                                    <label
                                        class={"check" + (" on" if a in rows[i].allergens else "")}
                                    >
                                        <input
                                            type="checkbox"
                                            checked={a in rows[i].allergens}
                                            onChange={lambda { flip_allergen(i, a); }}
                                        />
                                        {a}
                                    </label>
                                    for a in allergen_names
                                ]}
                            </div>
                                if rows[i].match_id == "" and rows[i].kind == "ingredient"
                                else <div class="checks">
                                    <Chips
                                        names={rows[i].allergens}
                                        none_text={"" if rows[i].kind == "recipe" else "no allergens"}
                                    />
                                </div>}
                        </div>
                        for i in indexes
                    ]}
                </div>
                <label class="field">
                    <span>Steps, one per line</span>
                    <textarea
                        name="steps"
                        rows="8"
                        value={steps}
                        onInput={lambda (e: any) { steps = e.target.value; }}
                    ></textarea>
                </label>
                {<Notice message={save_error} tone="bad" /> if save_error != "" else None}
                <div class="actions">
                    <button type="submit" class="btn primary" disabled={saving}>
                        {"Saving…" if saving else "Save recipe"}
                    </button>
                    <button
                        type="button"
                        class="btn"
                        onClick={lambda { phase = "write"; }}
                    >Back to the text</button>
                    <button type="button" class="btn ghost" onClick={start_over}>Start over</button>
                </div>
            </form>}
    </section>;
}
