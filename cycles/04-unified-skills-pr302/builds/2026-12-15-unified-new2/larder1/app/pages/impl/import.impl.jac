impl page -> JsxPage {
    has text: str = "";
    has reading: bool = False;
    has problem: str = "";
    has drafted: bool = False;
    has name: str = "";
    has servings: str = "1";
    has steps: str = "";
    has rows: list[Row] = [];
    has larder: list[IngredientView] = [];
    has saving: bool = False;
    has save_problem: str = "";

    async def read {
        problem = "";
        save_problem = "";
        if text.strip() == "" {
            problem = "Paste a recipe first.";
            return;
        }
        reading = True;
        try {
            d: Draft = await read_pasted(text);
            if d.error != "" {
                problem = d.error;
            } else {
                larder = await list_ingredients();
                name = d.name;
                servings = str(d.servings);
                steps = "\n".join(d.steps);
                rows = [
                    Row(
                        name=it.name,
                        qty=qty_text(it.qty),
                        unit=it.unit,
                        match_id=it.match_id,
                        price=str(it.price),
                        allergens=it.allergens,
                    )
                    for it in d.items
                ];
                drafted = True;
            }
        } except RemoteError as err {
            problem = err.detail or "Couldn't reach Larder. Check your connection and try again.";
        }
        reading = False;
    }

    async def submit(e: any) {
        e.preventDefault();
        await read();
    }

    def change(n: int, row: Row) {
        rows = [row if k == n else x for (k, x) in enumerate(rows)];
    }

    def matched(n: int, row: Row, id: str) {
        found = [i for i in larder if i.id == id];
        if len(found) > 0 {
            i = found[0];
            change(
                n,
                Row(
                    name=i.name,
                    qty=row.qty,
                    unit=i.unit,
                    match_id=i.id,
                    price=str(i.price),
                    allergens=i.allergens,
                ),
            );
        } else {
            change(
                n,
                Row(
                    name=row.name,
                    qty=row.qty,
                    unit=row.unit,
                    match_id="",
                    price=row.price,
                    allergens=row.allergens,
                ),
            );
        }
    }

    async def save {
        save_problem = "";
        count = parseInt(servings);
        if isNaN(count) {
            save_problem = "Servings is a whole number, such as 4.";
            return;
        }
        items: list[DraftItem] = [];
        for row in rows {
            q = parseFloat(row.qty);
            p = parseFloat(row.price) if row.match_id == "" else 0.0;
            if isNaN(q) or q <= 0 {
                save_problem = f"Give {row.name or 'each ingredient'} a quantity above zero.";
                return;
            }
            if isNaN(p) or p < 0 {
                save_problem = f"Give {row.name or 'each new ingredient'} a price per unit.";
                return;
            }
            items = items + [
                DraftItem(
                    name=row.name,
                    qty=q,
                    unit=row.unit,
                    match_id=row.match_id,
                    price=p,
                    allergens=row.allergens,
                ),
            ];
        }
        saving = True;
        try {
            made: RecipeSummary = await save_draft(
                Draft(name=name, servings=count, steps=steps.split("\n"), items=items, error="")
            );
            navigate("/recipe/" + made.id);
        } except RemoteError as err {
            save_problem = err.detail or "Couldn't save. Try again.";
        }
        saving = False;
    }

    def start_over {
        drafted = False;
        rows = [];
        problem = "";
        save_problem = "";
    }

    if not drafted {
        return <section>
            <h1>Import a recipe with AI</h1>
            <form className="card stack" onSubmit={submit}>
                <label>Paste a recipe: its name, ingredients and steps
                    <textarea
                        name="pasted"
                        rows={14}
                        value={text}
                        placeholder="Pancakes (serves 4)\n200 g plain flour\n2 eggs\n300 ml milk\n\n1. Whisk everything together.\n2. Fry in a hot pan."
                        onInput={lambda (e: any) { text = e.target.value; }}
                    /></label>
                <p
                    className="hint"
                >AI reads it, matches ingredients you already have, and proposes the new ones. You review everything before it's saved.</p>
                <ErrorBox
                    message={problem}
                    onRetry={read if problem != "" and text.strip() != "" else None}
                />
                {<Spinner label="Reading your recipe… this can take up to a minute." />
                    if reading
                    else None}
                <div>
                    <button type="submit" className="primary" disabled={reading}>
                        {"Reading…" if reading else "Read with AI"}
                    </button>
                </div>
            </form>
        </section>;
    }
    return <section>
        <div className="row between">
            <h1>Review the recipe</h1>
            <button className="ghost" onClick={start_over}>← Paste again</button>
        </div>
        <div
            className="notice"
        >Nothing is saved yet. Check the matches, quantities and prices, then save.</div>
        <div className="card stack">
            <div className="row wrap">
                <label className="grow">Name
                    <input
                        name="name"
                        value={name}
                        onInput={lambda (e: any) { name = e.target.value; }}
                    /></label>
                <label>Servings
                    <input
                        name="servings"
                        className="num"
                        type="number"
                        min="1"
                        value={servings}
                        onInput={lambda (e: any) { servings = e.target.value; }}
                    /></label>
            </div>
        </div>
        <div className="card">
            <h2>Ingredients</h2>
            {[
                <div key={n} className="draft-row">
                    <div className="row wrap">
                        <label className="grow">In your larder
                            <select
                                value={row.match_id}
                                onChange={lambda (e: any) { matched(n, row, e.target.value); }}
                            >
                                <option value="">New ingredient</option>
                                {[
                                    <option key={i.id} value={i.id}>
                                        {i.name + " (" + i.unit + ")"}
                                    </option>
                                    for i in larder
                                ]}
                            </select></label>
                        <label>
                            {"Quantity (" + row.unit + ")"}
                            <input
                                className="num"
                                inputMode="decimal"
                                value={row.qty}
                                onInput={lambda (e: any) { change(n, Row(name=row.name, qty=e.target.value, unit=row.unit, match_id=row.match_id, price=row.price, allergens=row.allergens)); }}
                            />
                        </label>
                        <button
                            className="ghost small danger"
                            aria-label={"Leave out " + row.name}
                            onClick={lambda { rows = [x for (k, x) in enumerate(rows) if k != n]; }}
                        >✕</button>
                    </div>
                    {<div className="row wrap new-ing">
                        <span className="tag">new</span>
                        <label className="grow">Name
                                <input
                                value={row.name}
                                onInput={lambda (e: any) { change(n, Row(name=e.target.value, qty=row.qty, unit=row.unit, match_id="", price=row.price, allergens=row.allergens)); }}
                            /></label>
                        <label>Unit
                                <select
                                value={row.unit}
                                onChange={lambda (e: any) { change(n, Row(name=row.name, qty=row.qty, unit=e.target.value, match_id="", price=row.price, allergens=row.allergens)); }}
                            >
                                {[<option key={u} value={u}>{u}</option> for u in UNITS]}
                            </select></label>
                        <label>
                            {"Price per " + row.unit}
                            <input
                                className="num"
                                inputMode="decimal"
                                value={row.price}
                                onInput={lambda (e: any) { change(n, Row(name=row.name, qty=row.qty, unit=row.unit, match_id="", price=e.target.value, allergens=row.allergens)); }}
                            />
                        </label>
                        <div className="full">
                            <AllergenPicker
                                chosen={row.allergens}
                                onChange={lambda (picked: list[str]) { change(n, Row(name=row.name, qty=row.qty, unit=row.unit, match_id="", price=row.price, allergens=picked)); }}
                            />
                        </div>
                    </div>
                        if row.match_id == ""
                        else <div className="small muted">
                            {"Matched to your " + row.name + " · "}
                            <AllergenTags items={row.allergens} none_text="no allergens" />
                        </div>}
                </div>
                for (n, row) in enumerate(rows)
            ]}
            {<p className="muted">No ingredients left.</p> if len(rows) == 0 else None}
        </div>
        <div className="card">
            <h2>Steps</h2>
            <label>One per line
                <textarea
                    rows={8}
                    value={steps}
                    onInput={lambda (e: any) { steps = e.target.value; }}
                /></label>
        </div>
        <ErrorBox message={save_problem} />
        <div className="row">
            <button className="primary" disabled={saving} onClick={save}>
                {"Saving…" if saving else "Save recipe"}
            </button>
            <Link to="/recipes">Cancel</Link>
        </div>
    </section>;
}
