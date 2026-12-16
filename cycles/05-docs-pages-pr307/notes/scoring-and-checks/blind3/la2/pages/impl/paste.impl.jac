impl Row.copied -> Row {
    return Row(
        name=self.name,
        qty=self.qty,
        unit=self.unit,
        pick=self.pick,
        price=self.price,
        allergens=self.allergens,
    );
}

impl page -> JsxPage {
    has text: str = "";
    has reading: bool = False;
    has read_error: str = "";
    has drafted: bool = False;
    has name: str = "";
    has servings: str = "4";
    has steps: str = "";
    has rows: list[Row] = [];
    has larder: list[IngredientView] = [];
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
            larder = await list_ingredients();
            reply = await draft_from_text(text);
            if reply.ok and reply.draft is not None {
                d = reply.draft;
                name = d.name;
                servings = str(d.servings);
                steps = "\n".join(d.steps);
                rows = [
                    Row(
                        name=it.name,
                        qty=amount(it.quantity),
                        unit=it.unit,
                        pick=it.ingredient_id,
                        price=str(it.price),
                        allergens=it.allergens,
                    )
                    for it in d.items
                ];
                drafted = True;
                save_error = "";
            } else {
                read_error = reply.error;
            }
        } except RemoteError as err {
            read_error = f"Couldn't reach Larder's server: {err.detail}";
        }
        reading = False;
    }

    async def submit_text(e: any) {
        e.preventDefault();
        await read();
    }

    def put(n: int, row: Row) {
        rows = [row if i == n else x for (i, x) in enumerate(rows)];
    }

    def set_name(n: int, v: str) {
        c = rows[n].copied();
        c.name = v;
        put(n, c);
    }

    def set_qty(n: int, v: str) {
        c = rows[n].copied();
        c.qty = v;
        put(n, c);
    }

    def set_unit(n: int, v: str) {
        c = rows[n].copied();
        c.unit = v;
        put(n, c);
    }

    def set_price(n: int, v: str) {
        c = rows[n].copied();
        c.price = v;
        put(n, c);
    }

    def set_match(n: int, v: str) {
        c = rows[n].copied();
        c.pick = v;
        for i in larder {
            if i.id == v {
                c.name = i.name;
                c.unit = i.unit;
                c.price = str(i.price);
                c.allergens = i.allergens;
            }
        }
        put(n, c);
    }

    def flip_allergen(n: int, a: str) {
        c = rows[n].copied();
        c.allergens = [x for x in c.allergens if x != a] if a in c.allergens else c.allergens + [a];
        put(n, c);
    }

    def drop_row(n: int) {
        rows = [x for (i, x) in enumerate(rows) if i != n];
    }

    def start_over {
        drafted = False;
        rows = [];
        save_error = "";
        read_error = "";
    }

    async def save {
        count = int(servings) if servings.strip().isdigit() else 0;
        if count < 1 {
            save_error = "Servings must be a whole number, 1 or more.";
            return;
        }
        items: list[DraftItem] = [];
        for r in rows {
            q = float(r.qty) if r.qty.strip() != "" else 0.0;
            p = float(r.price) if r.price.strip() != "" else 0.0;
            if isNaN(q) or q <= 0 {
                save_error = f"Give {r.name or 'every ingredient'} a quantity more than 0.";
                return;
            }
            if isNaN(p) or p < 0 {
                save_error = f"Give {r.name or 'every new ingredient'} a price of 0 or more.";
                return;
            }
            items = items + [
                DraftItem(
                    name=r.name,
                    quantity=q,
                    unit=r.unit,
                    ingredient_id=r.pick,
                    price=p,
                    allergens=r.allergens,
                ),
            ];
        }
        saving = True;
        save_error = "";
        try {
            done = await save_draft(
                Draft(name=name, servings=count, steps=steps.split("\n"), items=items)
            );
            if done.ok {
                navigate(f"/recipe/{done.id}");
            } else {
                save_error = done.error;
            }
        } except RemoteError as err {
            save_error = f"Couldn't save: {err.detail}";
        }
        saving = False;
    }

    async def submit_draft(e: any) {
        e.preventDefault();
        await save();
    }

    new_count = len([r for r in rows if r.pick == ""]);

    if not drafted {
        return <div>
            <div className="page-head">
                <div>
                    <h1>Paste a recipe</h1>
                    <p
                    >Paste one from anywhere. AI reads its ingredients, amounts and steps, and you check them before saving.</p>
                </div>
            </div>
            <section className="card">
                <form className="stack" onSubmit={submit_text}>
                    <label className="field">Recipe text
                        <textarea
                            style={{"minHeight": "16rem"}}
                            value={text}
                            disabled={reading}
                            placeholder="Banana bread\nMakes 8 slices\n\n3 ripe bananas\n250 g flour\n...\n\nMash the bananas, then..."
                            onInput={lambda (e: any) { text = e.target.value; }}
                        /></label>
                    <Notice text={read_error} onRetry={read if text.strip() != "" else None} />
                    <div className="row">
                        <button className="primary" type="submit" disabled={reading}>
                            {"Reading…" if reading else "Read with AI"}
                        </button>
                        {<Spinner label="AI is reading your recipe. This takes a few seconds." />
                            if reading
                            else None}
                    </div>
                </form>
            </section>
        </div>;
    }

    return <div>
        <div className="page-head">
            <div>
                <h1>Check the recipe</h1>
                <p>Nothing is saved yet. Correct anything AI got wrong, then save.</p>
            </div>
            <button type="button" onClick={start_over}>Start over</button>
        </div>
        <form className="stack" onSubmit={submit_draft}>
            <section className="card">
                <div className="row" style={{"alignItems": "flex-end"}}>
                    <label className="field" style={{"flex": "3", "minWidth": "200px"}}>Name
                        <input
                            value={name}
                            onInput={lambda (e: any) { name = e.target.value; }}
                        /></label>
                    <label className="field" style={{"flex": "1", "minWidth": "100px"}}>Servings
                        <input
                            inputMode="numeric"
                            value={servings}
                            onInput={lambda (e: any) { servings = e.target.value; }}
                        /></label>
                </div>
            </section>
            <section className="card" aria-labelledby="draft-items">
                <div className="spread">
                    <h2 id="draft-items">Ingredients</h2>
                    <span className="small muted">{len(rows)
                            - new_count} from your larder · {new_count} new</span>
                </div>
                {<p className="empty">No ingredients. Start over and paste the full recipe.</p>
                    if len(rows) == 0
                    else None}
                <div className="table-wrap">
                    <table>
                        <thead>
                            <tr>
                                <th>Larder match</th>
                                <th>Name</th>
                                <th className="num">Quantity</th>
                                <th>Price per unit and allergens (new only)</th>
                                <th><span className="sr-only">Actions</span></th>
                            </tr>
                        </thead>
                        <tbody>
                            {[
                                <tr key={n}>
                                    <td style={{"minWidth": "180px"}}>
                                        <select
                                            aria-label={f"Larder match for {r.name}"}
                                            value={r.pick}
                                            onChange={lambda (e: any) { set_match(n, e.target.value); }}
                                        >
                                            <option value="">New ingredient</option>
                                            {[
                                                <option
                                                    key={i.id}
                                                    value={i.id}
                                                >{i.name} ({i.unit})</option>
                                                for i in larder
                                            ]}
                                        </select>
                                    </td>
                                    <td style={{"minWidth": "140px"}}>
                                        {<input
                                            aria-label="Name"
                                            value={r.name}
                                            onInput={lambda (e: any) { set_name(n, e.target.value); }}
                                        />
                                            if r.pick == ""
                                            else <b>{r.name}</b>}
                                    </td>
                                    <td className="num" style={{"minWidth": "170px"}}>
                                        <div className="row" style={{"flexWrap": "nowrap"}}>
                                            <input
                                                aria-label={f"Quantity of {r.name}"}
                                                inputMode="decimal"
                                                value={r.qty}
                                                onInput={lambda (e: any) { set_qty(n, e.target.value); }}
                                            />
                                            {<select
                                                aria-label={f"Unit of {r.name}"}
                                                style={{"width": "auto"}}
                                                value={r.unit}
                                                onChange={lambda (e: any) { set_unit(n, e.target.value); }}
                                            >
                                                {[
                                                    <option key={u} value={u}>{u}</option>
                                                    for u in UNITS
                                                ]}
                                            </select>
                                                if r.pick == ""
                                                else <span>{r.unit}</span>}
                                        </div>
                                    </td>
                                    <td style={{"minWidth": "220px"}}>
                                        {<div className="stack" style={{"gap": "0.4rem"}}>
                                            <input
                                                aria-label={f"Price per {r.unit} of {r.name}"}
                                                inputMode="decimal"
                                                value={r.price}
                                                onInput={lambda (e: any) { set_price(n, e.target.value); }}
                                            />
                                            <div className="checks">
                                                {[
                                                    <label
                                                        key={a}
                                                        className={"check on" if a in r.allergens else "check"}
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
                                            if r.pick == ""
                                            else <span>
                                                <span className="small muted">{unit_price(
                                                        float(r.price)
                                                    )} / {r.unit} · </span>
                                                <AllergenTags items={r.allergens} />
                                            </span>}
                                    </td>
                                    <td className="num">
                                        <button
                                            className="small danger"
                                            type="button"
                                            aria-label={f"Leave out {r.name}"}
                                            onClick={lambda { drop_row(n); }}
                                        >Remove</button>
                                    </td>
                                </tr>
                                for (n, r) in enumerate(rows)
                            ]}
                        </tbody>
                    </table>
                </div>
            </section>
            <section className="card">
                <label className="field">Steps, one per line
                    <textarea
                        style={{"minHeight": "10rem"}}
                        value={steps}
                        onInput={lambda (e: any) { steps = e.target.value; }}
                    /></label>
            </section>
            <Notice text={save_error} onRetry={save} />
            <div className="row">
                <button className="primary" type="submit" disabled={saving or len(rows) == 0}>
                    {"Saving…" if saving else "Save recipe"}
                </button>
                {<Spinner label="Saving…" /> if saving else None}
                <span className="small muted">New ingredients are added to your larder.</span>
            </div>
        </form>
    </div>;
}
