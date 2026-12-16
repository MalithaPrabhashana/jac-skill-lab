impl changed(it: DraftItem, field: str, text: str) -> DraftItem {
    name = text if field == "name" else it.name;
    amount = it.quantity;
    if field == "quantity" {
        amount = parseFloat(text);
        if isNaN(amount) {
            amount = 0.0;
        }
    }
    cost = it.price;
    if field == "price" {
        cost = parseFloat(text);
        if isNaN(cost) {
            cost = 0.0;
        }
    }
    unit = text if field == "unit" else it.unit;
    picked = it.allergens;
    if field == "allergen" {
        picked = [a for a in picked if a != text] if text in picked else picked + [text];
    }
    return DraftItem(
        name=name,
        kind=it.kind,
        existing_id=it.existing_id,
        quantity=amount,
        unit=unit,
        price=cost,
        allergens=picked,
    );
}

impl page -> JsxPage {
    has text: str = "";
    has reading: bool = False;
    has read_error: str = "";
    has ready: bool = False;
    has name: str = "";
    has servings: str = "4";
    has steps: str = "";
    has items: list[DraftItem] = [];
    has larder: list[IngredientView] = [];
    has others: list[RecipeSummary] = [];
    has saving: bool = False;
    has save_error: str = "";

    async def read {
        if text.strip() == "" {
            read_error = "Paste a recipe first.";
            return;
        }
        reading = True;
        read_error = "";
        try {
            got: DraftResult = await read_pasted(text);
            if got.ok and got.draft is not None {
                larder = await ingredients();
                others = await recipes();
                name = got.draft.name;
                servings = str(got.draft.servings);
                steps = "\n".join(got.draft.steps);
                items = got.draft.items;
                save_error = "";
                ready = True;
            } else {
                read_error = got.error;
            }
        } except RemoteError as failure {
            read_error = "Couldn't reach Larder: " + failure.detail;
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

    def edit(n: int, field: str, value: str) {
        put(n, changed(items[n], field, value));
    }

    def rematch(n: int, value: str) {
        it = items[n];
        for i in larder {
            if i.id == value {
                put(
                    n,
                    DraftItem(
                        name=i.name,
                        kind="ingredient",
                        existing_id=i.id,
                        quantity=it.quantity,
                        unit=i.unit,
                        price=i.price,
                        allergens=i.allergens,
                    ),
                );
                return;
            }
        }
        for r in others {
            if r.id == value {
                put(
                    n,
                    DraftItem(
                        name=r.name,
                        kind="recipe",
                        existing_id=r.id,
                        quantity=it.quantity,
                        unit="servings",
                    ),
                );
                return;
            }
        }
        put(
            n,
            DraftItem(
                name=it.name,
                kind="ingredient",
                existing_id="",
                quantity=it.quantity,
                unit=it.unit if it.unit in UNITS else "g",
                price=it.price,
                allergens=it.allergens,
            ),
        );
    }

    def drop(n: int) {
        items = [x for (k, x) in enumerate(items) if k != n];
    }

    def add_row {
        items = items + [
            DraftItem(name="", kind="ingredient", existing_id="", quantity=0.0, unit="g"),
        ];
    }

    async def save(e: any) {
        e.preventDefault();
        count = parseInt(servings);
        if isNaN(count) or count < 1 {
            save_error = "Servings must be a whole number, 1 or more.";
            return;
        }
        saving = True;
        save_error = "";
        try {
            r: Outcome = await save_draft(
                Draft(name=name, servings=count, steps=steps.split("\n"), items=items)
            );
            if r.ok {
                navigate("/recipe/" + r.id);
            } else {
                save_error = r.error;
            }
        } except RemoteError as failure {
            save_error = "Couldn't save: " + failure.detail;
        }
        saving = False;
    }

    if not ready {
        return <>
            <div style={{"marginBottom": "0.5rem"}}><Link to="/recipes">← All recipes</Link></div>
            <div className="page-head">
                <div>
                    <h1>Paste a recipe</h1>
                    <p
                    >The AI turns it into a recipe, matching what you already have. You check it before it is saved.</p>
                </div>
            </div>
            <section className="card">
                <form className="form" onSubmit={submit}>
                    <label>Recipe text
                        <textarea
                            rows={14}
                            value={text}
                            disabled={reading}
                            placeholder="Banana bread (makes 8 slices)\n\n- 250 g plain flour\n- 3 ripe bananas\n- 2 eggs\n...\n\n1. Heat the oven to 180C.\n2. ..."
                            onInput={lambda (e: any) { text = e.target.value; }}
                        ></textarea></label>
                    {<Loading label="Reading your recipe… this takes a few seconds." />
                        if reading
                        else None}
                    <ErrorNote
                        message={read_error}
                        onRetry={read if read_error != "" and text.strip() != "" else None}
                    />
                    <div className="actions">
                        <button className="primary" type="submit" disabled={reading}>
                            {"Reading…" if reading else "Read with AI"}
                        </button>
                    </div>
                </form>
            </section>
        </>;
    }

    return <>
        <div className="page-head">
            <div>
                <h1>Check the recipe</h1>
                <p>Correct anything the AI got wrong. Nothing is saved until you press Save.</p>
            </div>
            <div className="actions">
                <button onClick={lambda { ready = False; }}>← Back to the text</button>
            </div>
        </div>
        <form className="stack" onSubmit={save}>
            <section className="card form">
                <div className="field-row">
                    <label>Name<input
                            value={name}
                            onInput={lambda (e: any) { name = e.target.value; }}
                        /></label>
                    <label>Servings it makes<input
                            type="number"
                            min="1"
                            step="1"
                            value={servings}
                            onInput={lambda (e: any) { servings = e.target.value; }}
                        /></label>
                </div>
                <label>
                    <span>Steps <span className="muted small">(one per line)</span></span>
                    <textarea
                        value={steps}
                        onInput={lambda (e: any) { steps = e.target.value; }}
                    ></textarea>
                </label>
            </section>
            <section className="card">
                <div className="card-head">
                    <h2>What it uses</h2>
                    <span className="muted small">{len([
                            x
                            for x in items
                            if x.existing_id == ""
                        ])} new to your larder</span>
                </div>
                <div className="table-wrap">
                    <table className="table">
                        <thead>
                            <tr>
                                <th>Item</th>
                                <th>Matches</th>
                                <th>Quantity</th>
                                <th>New ingredient details</th>
                                <th><span className="sr-only">Remove</span></th>
                            </tr>
                        </thead>
                        <tbody>
                            {[
                                <tr key={str(n)}>
                                    <td style={{"minWidth": "150px"}}>
                                        {<input
                                            aria-label="Name"
                                            value={it.name}
                                            onInput={lambda (e: any) { edit(n, "name", e.target.value); }}
                                        />
                                            if it.existing_id == ""
                                            else <strong>{it.name}</strong>}
                                    </td>
                                    <td style={{"minWidth": "160px"}}>
                                        <select
                                            aria-label={"What " + it.name + " is"}
                                            value={it.existing_id}
                                            onChange={lambda (e: any) { rematch(n, e.target.value); }}
                                        >
                                            <option value="">New ingredient</option>
                                            <optgroup label="In your larder">
                                                {[
                                                    <option
                                                        key={i.id}
                                                        value={i.id}
                                                    >{i.name} ({i.unit})</option>
                                                    for i in larder
                                                ]}
                                            </optgroup>
                                            <optgroup label="Your recipes">
                                                {[
                                                    <option key={r.id} value={r.id}>
                                                        {r.name}
                                                    </option>
                                                    for r in others
                                                ]}
                                            </optgroup>
                                        </select>
                                    </td>
                                    <td style={{"minWidth": "150px"}}>
                                        <span className="actions" style={{"flexWrap": "nowrap"}}>
                                            <input
                                                aria-label={"Quantity of " + it.name}
                                                type="number"
                                                min="0"
                                                step="any"
                                                style={{"width": "6rem"}}
                                                value={it.quantity}
                                                onInput={lambda (e: any) { edit(n, "quantity", e.target.value); }}
                                            />
                                            {<select
                                                aria-label="Unit"
                                                style={{"width": "5.5rem"}}
                                                value={it.unit}
                                                onChange={lambda (e: any) { edit(n, "unit", e.target.value); }}
                                            >
                                                {[
                                                    <option key={u} value={u}>{u}</option>
                                                    for u in UNITS
                                                ]}
                                            </select>
                                                if it.existing_id == ""
                                                else <span className="muted small">{it.unit}</span>}
                                        </span>
                                    </td>
                                    <td style={{"minWidth": "260px"}}>
                                        {<div className="stack" style={{"gap": "0.4rem"}}>
                                            <label
                                                className="small"
                                                style={{"flexDirection": "row", "alignItems": "center", "fontWeight": "500"}}
                                            >$
                                        <input
                                                    aria-label={"Price per " + it.unit}
                                                    type="number"
                                                    min="0"
                                                    step="any"
                                                    style={{"width": "6.5rem"}}
                                                    value={it.price}
                                                    onInput={lambda (e: any) { edit(n, "price", e.target.value); }}
                                                /> per {it.unit}</label>
                                            <div className="checks">
                                                {[
                                                    <label key={a} className="check small">
                                                        <input
                                                            type="checkbox"
                                                            checked={a in it.allergens}
                                                            onChange={lambda { edit(n, "allergen", a); }}
                                                        />
                                                        {a}
                                                    </label>
                                                    for a in ALLERGENS
                                                ]}
                                            </div>
                                        </div>
                                            if it.existing_id == ""
                                            else <AllergenChips
                                                allergens={it.allergens}
                                                none_label={"" if it.kind == "recipe" else "no allergens"}
                                            />}
                                    </td>
                                    <td>
                                        <button
                                            type="button"
                                            className="ghost small danger"
                                            onClick={lambda { drop(n); }}
                                        >Remove</button>
                                    </td>
                                </tr>
                                for (n, it) in enumerate(items)
                            ]}
                        </tbody>
                    </table>
                </div>
                <div className="actions" style={{"marginTop": "0.75rem"}}>
                    <button type="button" className="small" onClick={add_row}>+ Add a line</button>
                </div>
            </section>
            <ErrorNote message={save_error} />
            <div className="actions">
                <button className="primary" type="submit" disabled={saving}>
                    {"Saving…" if saving else "Save recipe"}
                </button>
                <Link to="/recipes" className="button">Cancel</Link>
            </div>
        </form>
    </>;
}
