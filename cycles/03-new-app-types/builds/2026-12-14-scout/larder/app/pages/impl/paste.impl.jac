impl page -> JsxPage {
    has text: str = "";
    has reading: bool = False;
    has failure: str = "";
    has reviewing: bool = False;
    has name: str = "";
    has servings: str = "4";
    has steps: str = "";
    has items: list[DraftItem] = [];
    has larder: list[IngredientInfo] = [];
    has saving: bool = False;
    has problem: str = "";
    has version: int = 0;

    async def read {
        if text.strip() == "" {
            failure = "Paste a recipe first.";
            return;
        }
        reading = True;
        failure = "";
        problem = "";
        try {
            reply: DraftReply = await read_pasted(text);
            ings: list[IngredientInfo] = await list_ingredients();
            larder = ings;
            if reply.ok and reply.draft is not None {
                d = reply.draft;
                name = d.name;
                servings = str(d.servings);
                steps = "\n".join(d.steps);
                items = d.items;
                version = version + 1;
                reviewing = True;
            } else {
                failure = reply.error if reply.error != "" else "The AI gave no recipe back.";
            }
        } except RemoteError as err {
            failure = f"Couldn't reach Larder: {err.detail}";
        }
        reading = False;
    }

    async def submit(e: any) {
        e.preventDefault();
        await read();
    }

    def change(n: int, changed: DraftItem) {
        items = [changed if k == n else it for (k, it) in enumerate(items)];
    }

    def pick_match(n: int, it: DraftItem, value: str) {
        if value == "" {
            change(
                n,
                DraftItem(
                    name=it.name,
                    qty=it.qty,
                    unit=it.unit,
                    match_id="",
                    price=it.price,
                    allergens=it.allergens,
                ),
            );
            return;
        }
        for ing in larder {
            if ing.id == value {
                change(
                    n,
                    DraftItem(
                        name=ing.name,
                        qty=it.qty,
                        unit=ing.unit,
                        match_id=ing.id,
                        price=ing.price,
                        allergens=ing.allergens,
                    ),
                );
            }
        }
    }

    def set_name(n: int, it: DraftItem, value: str) {
        change(
            n,
            DraftItem(
                name=value,
                qty=it.qty,
                unit=it.unit,
                match_id=it.match_id,
                price=it.price,
                allergens=it.allergens,
            ),
        );
    }

    def set_qty(n: int, it: DraftItem, value: str) {
        amount = parseFloat(value);
        change(
            n,
            DraftItem(
                name=it.name,
                qty=0.0 if isNaN(amount) else amount,
                unit=it.unit,
                match_id=it.match_id,
                price=it.price,
                allergens=it.allergens,
            ),
        );
    }

    def set_unit(n: int, it: DraftItem, value: str) {
        change(
            n,
            DraftItem(
                name=it.name,
                qty=it.qty,
                unit=value,
                match_id=it.match_id,
                price=it.price,
                allergens=it.allergens,
            ),
        );
    }

    def set_price(n: int, it: DraftItem, value: str) {
        amount = parseFloat(value);
        change(
            n,
            DraftItem(
                name=it.name,
                qty=it.qty,
                unit=it.unit,
                match_id=it.match_id,
                price=0.0 if isNaN(amount) else amount,
                allergens=it.allergens,
            ),
        );
    }

    def flip(n: int, it: DraftItem, a: str) {
        now = [x for x in it.allergens if x != a] if a in it.allergens else it.allergens + [a];
        change(
            n,
            DraftItem(
                name=it.name,
                qty=it.qty,
                unit=it.unit,
                match_id=it.match_id,
                price=it.price,
                allergens=now,
            ),
        );
    }

    def drop(n: int) {
        items = [it for (k, it) in enumerate(items) if k != n];
        version = version + 1;
    }

    def add_row {
        items = items + [
            DraftItem(name="", qty=0.0, unit="g", match_id="", price=0.0, allergens=[]),
        ];
    }

    def start_over {
        reviewing = False;
        problem = "";
        failure = "";
    }

    async def save(e: any) {
        e.preventDefault();
        problem = "";
        count = parseInt(servings);
        if isNaN(count) or count < 1 {
            problem = "Servings must be a whole number of at least 1.";
            return;
        }
        saving = True;
        try {
            done: Outcome = await save_draft(
                DraftRecipe(name=name, servings=count, steps=steps.split("\n"), items=items)
            );
            if done.ok {
                navigate(f"/recipe/{done.id}");
            } else {
                problem = done.message;
            }
        } except RemoteError as err {
            problem = f"Couldn't save: {err.detail}";
        }
        saving = False;
    }

    paste_form = <form className="card stack" onSubmit={submit}>
        <label className="field">Recipe text
            <textarea
                rows={14}
                value={text}
                placeholder="Paste a recipe from anywhere: a title, the ingredients and the method."
                onInput={lambda (e: any) { text = e.target.value; }}
                disabled={reading}
            /></label>
        {<ErrorBox message={failure} onRetry={read} /> if failure != "" else None}
        {<Spinner label="AI is reading your recipe… this can take a little while." />
            if reading
            else None}
        <div className="row">
            <button className="btn primary" type="submit" disabled={reading}>
                {"Reading…" if reading else "✨ Read with AI"}
            </button>
            {<button
                className="btn ghost"
                type="button"
                onClick={lambda { text = SAMPLE; }}
            >Use an example</button>
                if text == ""
                else None}
        </div>
    </form>;

    new_count = len([it for it in items if it.match_id == ""]);

    rows = [
        <tr key={f"{version}-{n}"}>
            <td>
                <select
                    value={it.match_id}
                    onChange={lambda (e: any) { pick_match(n, it, e.target.value); }}
                >
                    <option value="">➕ New ingredient</option>
                    {[<option key={ing.id} value={ing.id}>{ing.name}</option> for ing in larder]}
                </select>
                {<input
                    className="mt"
                    value={it.name}
                    placeholder="Name"
                    onInput={lambda (e: any) { set_name(n, it, e.target.value); }}
                />
                    if it.match_id == ""
                    else None}
            </td>
            <td className="num">
                <input
                    className="small"
                    inputMode="decimal"
                    defaultValue={qty_text(it.qty)}
                    onInput={lambda (e: any) { set_qty(n, it, e.target.value); }}
                />
            </td>
            <td>
                {<select
                    className="small"
                    value={it.unit}
                    onChange={lambda (e: any) { set_unit(n, it, e.target.value); }}
                >
                    <option value="g">g</option>
                    <option value="ml">ml</option>
                    <option value="piece">piece</option>
                </select>
                    if it.match_id == ""
                    else <span>{it.unit}</span>}
            </td>
            <td>
                {<input
                    className="small"
                    inputMode="decimal"
                    defaultValue={str(it.price)}
                    onInput={lambda (e: any) { set_price(n, it, e.target.value); }}
                    title="Price per unit, an AI estimate: check it"
                />
                    if it.match_id == ""
                    else <span className="muted">in larder</span>}
            </td>
            <td>
                {<div className="checks">
                    {[
                        <label key={a} className={"check" + (" on" if a in it.allergens else "")}>
                            <input
                                type="checkbox"
                                checked={a in it.allergens}
                                onChange={lambda { flip(n, it, a); }}
                            />
                            {a}
                        </label>
                        for a in ALLERGEN_CHOICES
                    ]}
                </div>
                    if it.match_id == ""
                    else <AllergenTags names={it.allergens} />}
            </td>
            <td className="actions">
                <button
                    className="btn small danger"
                    type="button"
                    onClick={lambda { drop(n); }}
                    title="Leave out"
                >✕</button>
            </td>
        </tr>
        for (n, it) in enumerate(items)
    ];

    review = <form className="stack" onSubmit={save}>
        <div className="card stack">
            <div className="row between wrap">
                <h2>Review the recipe</h2>
                <span className="pill">read by AI: check before saving</span>
            </div>
            <div className="row wrap">
                <label className="field grow">Name<input
                        value={name}
                        onInput={lambda (e: any) { name = e.target.value; }}
                    /></label>
                <label className="field">Servings<input
                        className="small"
                        type="number"
                        min="1"
                        value={servings}
                        onInput={lambda (e: any) { servings = e.target.value; }}
                    /></label>
            </div>
        </div>
        <div className="card stack">
            <div className="row between wrap">
                <h2>Ingredients</h2>
                <span className="muted">{len(items)
                        - new_count} from your larder · {new_count} new</span>
            </div>
            <div className="table-wrap">
                <table className="table">
                    <thead>
                        <tr>
                            <th>Ingredient</th>
                            <th className="num">Quantity</th>
                            <th>Unit</th>
                            <th>Price per unit</th>
                            <th>Allergens</th>
                            <th />
                        </tr>
                    </thead>
                    <tbody>{rows}</tbody>
                </table>
            </div>
            <div>
                <button className="btn small" type="button" onClick={add_row}>+ Add a line</button>
            </div>
            {<p
                className="muted"
            >New ingredients are added to your larder when you save. Their prices are AI estimates: correct them here or later in the larder.</p>
                if new_count > 0
                else None}
        </div>
        <div className="card stack">
            <label className="field">Steps, one per line<textarea
                    rows={8}
                    value={steps}
                    onInput={lambda (e: any) { steps = e.target.value; }}
                /></label>
        </div>
        {<div className="error-box" role="alert">{problem}</div> if problem != "" else None}
        <div className="row">
            <button className="btn primary" type="submit" disabled={saving}>
                {"Saving…" if saving else "Save recipe"}
            </button>
            <button
                className="btn ghost"
                type="button"
                onClick={start_over}
            >Back to the text</button>
        </div>
    </form>;

    return <section className="stack">
        <div className="head">
            <h1>Paste a recipe</h1>
            <p
                className="muted"
            >AI turns it into ingredients, quantities and steps, matched to what is already in your larder. You review it before anything is saved.</p>
        </div>
        {review if reviewing else paste_form}
    </section>;
}
