impl put_text(xs: list[str], n: int, value: str) -> list[str] {
    return [value if k == n else x for (k, x) in enumerate(xs)];
}

impl put_list(xs: list[list[str]], n: int, value: list[str]) -> list[list[str]] {
    return [value if k == n else x for (k, x) in enumerate(xs)];
}

impl bulk_of(price: float, unit: str) -> str {
    if price <= 0 {
        return "";
    }
    return amount(price * 1000) if unit != "piece" else amount(price);
}

impl per_unit(text: str, unit: str) -> float {
    if text.strip() == "" {
        return 0.0;
    }
    value = float(text);
    if not (value >= 0) {
        return -1.0;
    }
    return value / 1000 if unit != "piece" else value;
}

impl bulk_label(unit: str) -> str {
    if unit == "g" {
        return "per kg";
    }
    if unit == "ml" {
        return "per litre";
    }
    return "each";
}

impl kind_label(kind: str) -> str {
    if kind == "ingredient" {
        return "in your larder";
    }
    if kind == "recipe" {
        return "your recipe";
    }
    return "new to your larder";
}

impl page -> JsxPage {
    has text: str = "";
    has reading: bool = False;
    has read_error: str = "";
    has have_draft: bool = False;
    has name: str = "";
    has servings: str = "";
    has steps: str = "";
    has kinds: list[str] = [];
    has refs: list[str] = [];
    has names: list[str] = [];
    has qtys: list[str] = [];
    has units: list[str] = [];
    has notes: list[str] = [];
    has allergens: list[list[str]] = [];
    has prices: list[str] = [];
    has keep: list[str] = [];
    has saving: bool = False;
    has save_error: str = "";

    def show(d: Draft) {
        name = d.name;
        servings = str(d.servings);
        steps = "\n".join(d.steps);
        kinds = [i.kind for i in d.items];
        refs = [i.ref_id for i in d.items];
        names = [i.name for i in d.items];
        qtys = [amount(i.quantity) for i in d.items];
        units = [i.unit for i in d.items];
        notes = [i.note for i in d.items];
        allergens = [i.allergens for i in d.items];
        prices = [bulk_of(i.price, i.unit) for i in d.items];
        keep = ["yes" for i in d.items];
        have_draft = True;
    }

    async def read {
        read_error = "";
        save_error = "";
        if len(text.strip()) < 20 {
            read_error = "Paste a whole recipe first: its ingredients with quantities, and its "
                "method.";
            return;
        }
        reading = True;
        try {
            result = await parse_recipe(text);
            d = result.draft;
            if result.ok and d is not None {
                show(d);
            } else {
                read_error = result.error
                    if result.error != ""
                    else "The AI couldn't read that recipe. Try again.";
            }
        } except RemoteError as err {
            read_error = error_text(err, "reach the AI");
        }
        reading = False;
    }

    async def submit_text(e: any) {
        e.preventDefault();
        await read();
    }

    def start_over {
        have_draft = False;
        save_error = "";
        read_error = "";
    }

    def toggle_allergen(n: int, a: str, on: bool) {
        now = allergens[n];
        allergens = put_list(allergens, n, [x for x in now if x != a] + ([a] if on else []));
    }

    async def save {
        save_error = "";
        items: list[DraftItem] = [];
        for (n, kind) in enumerate(kinds) {
            if keep[n] != "yes" {
                continue;
            }
            qty = float(qtys[n]) if qtys[n].strip() != "" else 0.0;
            if not (qty > 0) {
                save_error = f"Give {names[n]} an amount greater than 0, or remove it.";
                return;
            }
            price = per_unit(prices[n], units[n]) if kind == "new" else 0.0;
            if price < 0 {
                save_error = f"Check the price of {names[n]}.";
                return;
            }
            items.append(
                DraftItem(
                    kind=kind,
                    name=names[n],
                    quantity=qty,
                    unit=units[n],
                    ref_id=refs[n],
                    allergens=allergens[n],
                    price=price,
                    note=notes[n],
                ),
            );
        }
        if len(items) == 0 {
            save_error = "Keep at least one ingredient.";
            return;
        }
        count = int(float(servings)) if servings.strip() != "" else 0;
        saving = True;
        try {
            done = await save_draft(
                Draft(name=name, servings=count, steps=steps.split("\n"), items=items)
            );
            if done.ok {
                navigate("/recipe/" + done.id);
            } else {
                save_error = done.message;
            }
        } except RemoteError as err {
            save_error = error_text(err, "save the recipe");
        }
        saving = False;
    }

    kept = len([k for k in keep if k == "yes"]);
    fresh = len([n for (n, k) in enumerate(kinds) if k == "new" and keep[n] == "yes"]);

    if not have_draft {
        return <div>
            <div className="page-head">
                <div>
                    <h1>Import a recipe</h1>
                    <p
                    >Paste a recipe from anywhere. AI reads it, matches ingredients you already have, and you check it before it's saved.</p>
                </div>
            </div>
            <form className="card stack" onSubmit={submit_text} aria-label="Paste a recipe">
                <label>Recipe text
                    <textarea
                        rows={14}
                        value={text}
                        disabled={reading}
                        placeholder="Pancakes (serves 4)\n\n200g plain flour\n2 eggs\n300ml milk\n\n1. Whisk everything together.\n2. Fry ladlefuls in a hot pan."
                        onInput={lambda (e: any) { text = e.target.value; }}
                    /></label>
                <Notice
                    kind="error"
                    text={read_error}
                    retry={read if len(text.strip()) >= 20 else None}
                />
                {<Loading text="Reading your recipe with AI… this usually takes a few seconds." />
                    if reading
                    else None}
                <div className="row">
                    <button type="submit" disabled={reading}>
                        {"Reading…" if reading else "Read with AI"}
                    </button>
                    {<button
                        type="button"
                        className="secondary"
                        onClick={lambda {
                            text = "";
                            read_error = "";
                        }}
                    >Clear</button>
                        if text != "" and not reading
                        else None}
                </div>
            </form>
        </div>;
    }

    return <div className="stack">
        <div className="page-head">
            <div>
                <h1>Check the recipe</h1>
                <p>Correct anything the AI got wrong. Nothing is saved until you press Save.</p>
            </div>
            <button
                type="button"
                className="secondary"
                onClick={start_over}
            >Back to the text</button>
        </div>
        <section className="card stack" aria-label="Recipe details">
            <div className="form-grid">
                <label>Name<input
                        value={name}
                        onInput={lambda (e: any) { name = e.target.value; }}
                    /></label>
                <label>Servings<input
                        type="number"
                        min="1"
                        step="1"
                        value={servings}
                        onInput={lambda (e: any) { servings = e.target.value; }}
                    /></label>
            </div>
            <label>Steps, one per line<textarea
                    rows={6}
                    value={steps}
                    onInput={lambda (e: any) { steps = e.target.value; }}
                /></label>
        </section>
        <section className="card stack" aria-label="Ingredients">
            <div className="spread">
                <h2 style={{"margin": "0"}}>Ingredients</h2>
                <span className="small muted">{kept} kept · {fresh} new to your larder</span>
            </div>
            <div className="table-wrap">
                <table>
                    <thead>
                        <tr>
                            <th>Item</th>
                            <th>Amount</th>
                            <th>Allergens</th>
                            <th>Price</th>
                            <th><span className="sr-only">Actions</span></th>
                        </tr>
                    </thead>
                    <tbody>
                        {[
                            <tr
                                key={str(n)}
                                style={{"opacity": "1" if keep[n] == "yes" else "0.45"}}
                            >
                                <td style={{"minWidth": "180px"}}>
                                    {<input
                                        aria-label={"Name of new ingredient " + str(n + 1)}
                                        value={names[n]}
                                        disabled={keep[n] != "yes"}
                                        onInput={lambda (e: any) { names = put_text(names, n, e.target.value); }}
                                    />
                                        if kinds[n] == "new"
                                        else <strong>{names[n]}</strong>}
                                    <div className="small muted">
                                        {kind_label(kinds[n])}
                                        {" · " + notes[n] if notes[n] != "" else ""}
                                    </div>
                                </td>
                                <td>
                                    <span className="row" style={{"flexWrap": "nowrap"}}>
                                        <input
                                            type="number"
                                            min="0"
                                            step="any"
                                            aria-label={"Amount of " + names[n]}
                                            value={qtys[n]}
                                            disabled={keep[n] != "yes"}
                                            onInput={lambda (e: any) { qtys = put_text(qtys, n, e.target.value); }}
                                            style={{"width": "5.5rem"}}
                                        />
                                        {<select
                                            aria-label={"Unit of " + names[n]}
                                            value={units[n]}
                                            disabled={keep[n] != "yes"}
                                            onChange={lambda (e: any) { units = put_text(units, n, e.target.value); }}
                                            style={{"width": "5.5rem"}}
                                        >
                                            {[
                                                <option key={u} value={u}>{u}</option>
                                                for u in UNITS
                                            ]}
                                        </select>
                                            if kinds[n] == "new"
                                            else <span className="small">{units[n]}</span>}
                                    </span>
                                </td>
                                <td>
                                    {<div className="checks" style={{"minWidth": "200px"}}>
                                        {[
                                            <label key={a} className="check small">
                                                <input
                                                    type="checkbox"
                                                    checked={a in allergens[n]}
                                                    disabled={keep[n] != "yes"}
                                                    onChange={lambda (e: any) { toggle_allergen(n, a, e.target.checked); }}
                                                />
                                                {a}
                                            </label>
                                            for a in ALLERGENS
                                        ]}
                                    </div>
                                        if kinds[n] == "new"
                                        else <AllergenChips
                                            allergens={allergens[n]}
                                            none_text="none"
                                        />}
                                </td>
                                <td>
                                    {<label className="small" style={{"minWidth": "110px"}}>
                                        <input
                                            type="number"
                                            min="0"
                                            step="any"
                                            placeholder="optional"
                                            aria-label={"Price of " + names[n] + " " + bulk_label(units[n])}
                                            value={prices[n]}
                                            disabled={keep[n] != "yes"}
                                            onInput={lambda (e: any) { prices = put_text(prices, n, e.target.value); }}
                                        />
                                        <span className="muted">{bulk_label(units[n])}</span>
                                    </label>
                                        if kinds[n] == "new"
                                        else <span className="small muted">
                                            {"from your larder"
                                                if kinds[n] == "ingredient"
                                                else "from the recipe"}
                                        </span>}
                                </td>
                                <td className="num">
                                    {<button
                                        type="button"
                                        className="danger"
                                        onClick={lambda { keep = put_text(keep, n, "no"); }}
                                        aria-label={"Remove " + names[n]}
                                    >Remove</button>
                                        if keep[n] == "yes"
                                        else <button
                                            type="button"
                                            className="ghost"
                                            onClick={lambda { keep = put_text(keep, n, "yes"); }}
                                            aria-label={"Keep " + names[n]}
                                        >Keep</button>}
                                </td>
                            </tr>
                            for (n, kind) in enumerate(kinds)
                        ]}
                    </tbody>
                </table>
            </div>
            {<p
                className="small muted"
                style={{"margin": "0"}}
            >New ingredients are added to your larder when you save. Leave a price empty to fill it in later on the <Link
                    to="/larder"
                >Larder</Link> page.</p>
                if fresh > 0
                else None}
        </section>
        <Notice
            kind="error"
            text={save_error}
            retry={save if save_error != "" else None}
            label="Save again"
        />
        <div className="row">
            <button type="button" onClick={save} disabled={saving}>
                {"Saving…" if saving else "Save recipe"}
            </button>
            <button
                type="button"
                className="secondary"
                onClick={start_over}
                disabled={saving}
            >Back to the text</button>
        </div>
    </div>;
}
