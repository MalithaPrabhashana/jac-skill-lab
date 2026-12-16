impl page -> JsxPage {
    has text: str = "";
    has reading: bool = False;
    has read_error: str = "";
    has ingredients: list[IngredientView] = [];
    has has_draft: bool = False;
    has name: str = "";
    has servings: str = "4";
    has steps: str = "";
    has items: list[DraftItem] = [];
    has prices: list[str] = [];
    has amounts: list[str] = [];
    has saving: bool = False;
    has save_error: str = "";

    async def load_larder {
        try {
            ingredients = await list_ingredients();
        } except RemoteError as err {
            ingredients = [];
        }
    }

    async can with entry {
        await load_larder();
    }

    async def read {
        read_error = "";
        save_error = "";
        if text.strip() == "" {
            read_error = "Paste a recipe first.";
            return;
        }
        reading = True;
        try {
            res: DraftResult = await parse_recipe(text);
            if res.ok and res.draft is not None {
                d: Draft = res.draft;
                await load_larder();
                name = d.name;
                servings = str(d.servings);
                steps = "\n".join(d.steps);
                items = d.items;
                prices = [str(round(i.price, 5)) for i in d.items];
                amounts = [qty(i.qty) for i in d.items];
                has_draft = True;
            } else {
                read_error = res.error;
            }
        } except RemoteError as err {
            read_error = "Couldn't reach Larder to read the recipe: " + str(err.detail);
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

    def drop_item(n: int) {
        items = [x for (k, x) in enumerate(items) if k != n];
        prices = [x for (k, x) in enumerate(prices) if k != n];
        amounts = [x for (k, x) in enumerate(amounts) if k != n];
    }

    def add_item {
        items = items + [
            DraftItem(name="", qty=0.0, unit="g", existing_id="", price=0.0, allergens=[]),
        ];
        prices = prices + ["0"];
        amounts = amounts + [""];
    }

    def pick_match(n: int, value: str) {
        it = items[n];
        if value == "" {
            change(
                n,
                DraftItem(
                    name=it.name,
                    qty=it.qty,
                    unit=it.unit,
                    existing_id="",
                    price=it.price,
                    allergens=it.allergens,
                ),
            );
            return;
        }
        for i in ingredients {
            if i.id == value {
                change(
                    n,
                    DraftItem(
                        name=i.name,
                        qty=it.qty,
                        unit=i.unit,
                        existing_id=i.id,
                        price=i.price,
                        allergens=i.allergens,
                    ),
                );
            }
        }
    }

    def toggle_allergen(n: int, a: str) {
        it = items[n];
        now = [x for x in it.allergens if x != a] if a in it.allergens else it.allergens + [a];
        change(
            n,
            DraftItem(
                name=it.name,
                qty=it.qty,
                unit=it.unit,
                existing_id=it.existing_id,
                price=it.price,
                allergens=now,
            ),
        );
    }

    def set_name(n: int, v: str) {
        it = items[n];
        change(
            n,
            DraftItem(
                name=v,
                qty=it.qty,
                unit=it.unit,
                existing_id=it.existing_id,
                price=it.price,
                allergens=it.allergens,
            ),
        );
    }

    def set_unit(n: int, v: str) {
        it = items[n];
        change(
            n,
            DraftItem(
                name=it.name,
                qty=it.qty,
                unit=v,
                existing_id=it.existing_id,
                price=it.price,
                allergens=it.allergens,
            ),
        );
    }

    def set_amount(n: int, v: str) {
        amounts = [v if k == n else x for (k, x) in enumerate(amounts)];
    }

    def set_price(n: int, v: str) {
        prices = [v if k == n else x for (k, x) in enumerate(prices)];
    }

    async def save {
        save_error = "";
        count = 0;
        try {
            count = int(servings.strip());
        } except Exception {
            save_error = "Servings must be a whole number.";
            return;
        }
        final: list[DraftItem] = [];
        for (n, it) in enumerate(items) {
            q = 0.0;
            p = 0.0;
            try {
                q = float(amounts[n].strip());
            } except Exception {
                save_error = "Give '"
                    + (it.name or "a new ingredient")
                    + "' a quantity as a number.";
                return;
            }
            try {
                p = float(prices[n].strip()) if it.existing_id == "" else it.price;
            } except Exception {
                save_error = "Give '" + (it.name or "a new ingredient") + "' a price as a number.";
                return;
            }
            final = final + [
                DraftItem(
                    name=it.name,
                    qty=q,
                    unit=it.unit,
                    existing_id=it.existing_id,
                    price=p,
                    allergens=it.allergens,
                ),
            ];
        }
        saving = True;
        try {
            res: Outcome = await save_draft(
                Draft(name=name, servings=count, steps=steps.split("\n"), items=final)
            );
            if res.ok {
                navigate("/recipe/" + res.id);
            } else {
                save_error = res.error;
            }
        } except RemoteError as err {
            save_error = "Couldn't save: " + str(err.detail);
        }
        saving = False;
    }

    new_count = len([i for i in items if i.existing_id == ""]);

    return <section className="page">
        <div className="page-head">
            <div>
                <h1>Import a recipe</h1>
                <p
                    className="muted"
                >Paste a recipe as plain text. AI reads it into a draft, matching ingredients you already have. Nothing is saved until you check it and press Save.</p>
            </div>
        </div>
        <form className="card stack" onSubmit={submit}>
            <label className="field">
                <span>Recipe text</span>
                <textarea
                    name="text"
                    rows={5 if has_draft else 12}
                    value={text}
                    placeholder="Pancakes\nServes 4\n\n200g plain flour\n2 eggs\n300ml milk\n1 tbsp butter\n\nWhisk the flour, eggs and milk into a batter. Rest 10 minutes. Fry in butter."
                    onInput={lambda (e: any) { text = e.target.value; }}
                />
            </label>
            {<div className="alert alert-info" role="status">
                <span className="loading-inline" style={{"padding": "0"}}><span
                        className="spinner"
                    /> AI is reading your recipe… this can take up to a minute.</span>
            </div>
                if reading
                else None}
            {<ErrorBox message={read_error} retry={read} />
                if read_error != "" and not reading
                else None}
            <div className="row-actions">
                <button className="btn btn-primary" type="submit" disabled={reading}>
                    {"Reading…"
                        if reading
                        else ("✨ Read again with AI" if has_draft else "✨ Read with AI")}
                </button>
                {<span className="hint">Reading again replaces the draft below.</span>
                    if has_draft
                    else None}
            </div>
        </form>
        {<div className="card stack draft">
            <div className="card-head">
                <h2>Review the draft</h2>
                <span className="small muted">{len(items)} ingredients · {len(items)
                        - new_count} from your larder · {new_count} new</span>
            </div>
            <div className="row">
                <label className="field">
                    <span>Name</span>
                    <input
                        name="draft_name"
                        value={name}
                        onInput={lambda (e: any) { name = e.target.value; }}
                    />
                </label>
                <label className="field">
                    <span>Servings</span>
                    <input
                        name="draft_servings"
                        type="number"
                        min="1"
                        value={servings}
                        onInput={lambda (e: any) { servings = e.target.value; }}
                    />
                </label>
            </div>
            <div className="table-wrap">
                <table className="table draft-table">
                    <thead>
                        <tr>
                            <th>Ingredient</th>
                            <th>Larder</th>
                            <th>Quantity</th>
                            <th>Unit</th>
                            <th>Price / unit</th>
                            <th>Allergens</th>
                            <th />
                        </tr>
                    </thead>
                    <tbody>
                        {[
                            <tr key={str(n)}>
                                <td>
                                    {<span className="strong">{it.name}</span>
                                        if it.existing_id != ""
                                        else <input
                                            aria-label="Ingredient name"
                                            value={it.name}
                                            onInput={lambda (e: any) { set_name(n, e.target.value); }}
                                        />}
                                </td>
                                <td>
                                    <select
                                        aria-label="Match in larder"
                                        value={it.existing_id}
                                        onChange={lambda (e: any) { pick_match(n, e.target.value); }}
                                    >
                                        <option value="">New ingredient</option>
                                        {[
                                            <option
                                                key={i.id}
                                                value={i.id}
                                            >{i.name} ({i.unit})</option>
                                            for i in ingredients
                                        ]}
                                    </select>
                                </td>
                                <td>
                                    <input
                                        aria-label="Quantity"
                                        inputMode="decimal"
                                        style={{"width": "6rem"}}
                                        value={amounts[n]}
                                        onInput={lambda (e: any) { set_amount(n, e.target.value); }}
                                    />
                                </td>
                                <td>
                                    {<span>{it.unit}</span>
                                        if it.existing_id != ""
                                        else <select
                                            aria-label="Unit"
                                            value={it.unit}
                                            onChange={lambda (e: any) { set_unit(n, e.target.value); }}
                                        >
                                            <option value="g">g</option>
                                            <option value="ml">ml</option>
                                            <option value="piece">piece</option>
                                        </select>}
                                </td>
                                <td>
                                    {<span className="nowrap">{unit_price(it.price, it.unit)}</span>
                                        if it.existing_id != ""
                                        else <input
                                            aria-label="Price per unit"
                                            inputMode="decimal"
                                            style={{"width": "6rem"}}
                                            value={prices[n]}
                                            onInput={lambda (e: any) { set_price(n, e.target.value); }}
                                        />}
                                </td>
                                <td>
                                    {<Chips items={it.allergens} />
                                        if it.existing_id != ""
                                        else <div className="checks">
                                            {[
                                                <label
                                                    key={a}
                                                    className={"check" + (" on" if a in it.allergens else "")}
                                                >
                                                    <input
                                                        type="checkbox"
                                                        checked={a in it.allergens}
                                                        onChange={lambda { toggle_allergen(n, a); }}
                                                    />
                                                    {a}
                                                </label>
                                                for a in ALLERGEN_LIST
                                            ]}
                                        </div>}
                                </td>
                                <td>
                                    <button
                                        className="x-btn"
                                        aria-label={"Remove " + it.name}
                                        onClick={lambda { drop_item(n); }}
                                    >✕</button>
                                </td>
                            </tr>
                            for (n, it) in enumerate(items)
                        ]}
                    </tbody>
                </table>
            </div>
            <div>
                <button
                    className="btn btn-sm btn-ghost"
                    onClick={lambda { add_item(); }}
                >+ Add an ingredient</button>
            </div>
            <label className="field">
                <span>Steps, one per line</span>
                <textarea
                    name="draft_steps"
                    rows={6}
                    value={steps}
                    onInput={lambda (e: any) { steps = e.target.value; }}
                />
            </label>
            {<p className="hint">Saving adds the {new_count} new {"ingredient"
                    if new_count == 1
                    else "ingredients"} to your larder with the prices and allergens shown.</p>
                if new_count > 0
                else None}
            {<div className="alert alert-error" role="alert">{save_error}</div>
                if save_error != ""
                else None}
            <div className="row-actions">
                <button className="btn btn-primary" onClick={save} disabled={saving}>
                    {"Saving…" if saving else "Save recipe"}
                </button>
                <button
                    className="btn btn-ghost"
                    onClick={lambda {
                        has_draft = False;
                        items = [];
                    }}
                >Discard draft</button>
            </div>
        </div>
            if has_draft
            else None}
    </section>;
}
