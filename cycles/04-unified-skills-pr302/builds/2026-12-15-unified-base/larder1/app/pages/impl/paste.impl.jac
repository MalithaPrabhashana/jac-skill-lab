impl page -> JsxPage {
    has text: str = "";
    has reading: bool = False;
    has problem: str = "";
    has reviewing: bool = False;
    has name: str = "";
    has servings: str = "";
    has steps_text: str = "";
    has items: list[DraftItem] = [];
    has qtys: list[str] = [];
    has prices: list[str] = [];
    has stock: list[IngredientView] = [];
    has save_problem: str = "";
    has saving: bool = False;

    async def read {
        problem = "";
        if text.strip() == "" {
            problem = "Paste a recipe first.";
            return;
        }
        reading = True;
        try {
            draft: RecipeDraft = await ai_read_recipe(text);
            if draft.error != "" {
                problem = draft.error;
            } else {
                stock = await list_ingredients();
                name = draft.name;
                servings = str(draft.servings);
                steps_text = "\n".join(draft.steps);
                items = draft.items;
                qtys = [qty_text(i.qty) for i in draft.items];
                prices = [str(i.price) for i in draft.items];
                save_problem = "";
                reviewing = True;
            }
        } except RemoteError as err {
            problem = "The AI request failed: " + err.detail;
        }
        reading = False;
    }

    async def submit(e: any) {
        e.preventDefault();
        await read();
    }

    def swap(n: int, made: DraftItem) {
        items = [made if k == n else it for (k, it) in enumerate(items)];
    }

    def rename(n: int, value: str) {
        it = items[n];
        swap(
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

    def set_unit(n: int, value: str) {
        it = items[n];
        swap(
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

    def toggle(n: int, a: str) {
        it = items[n];
        picked = [x for x in it.allergens if x != a] if a in it.allergens else it.allergens + [a];
        swap(
            n,
            DraftItem(
                name=it.name,
                qty=it.qty,
                unit=it.unit,
                match_id=it.match_id,
                price=it.price,
                allergens=picked,
            ),
        );
    }

    def pick_match(n: int, value: str) {
        it = items[n];
        if value == "" {
            swap(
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
        for s in stock {
            if s.id == value {
                swap(
                    n,
                    DraftItem(
                        name=s.name,
                        qty=it.qty,
                        unit=s.unit,
                        match_id=s.id,
                        price=s.price,
                        allergens=s.allergens,
                    ),
                );
            }
        }
    }

    def set_qty(n: int, value: str) {
        qtys = [value if k == n else q for (k, q) in enumerate(qtys)];
    }

    def set_price(n: int, value: str) {
        prices = [value if k == n else p for (k, p) in enumerate(prices)];
    }

    def drop(n: int) {
        items = [it for (k, it) in enumerate(items) if k != n];
        qtys = [q for (k, q) in enumerate(qtys) if k != n];
        prices = [p for (k, p) in enumerate(prices) if k != n];
    }

    async def save(e: any) {
        e.preventDefault();
        save_problem = "";
        count = 0;
        try {
            count = int(servings.strip());
        } except Exception {
            save_problem = "Servings must be a whole number.";
            return;
        }
        final: list[DraftItem] = [];
        for (n, it) in enumerate(items) {
            amount = 0.0;
            cost = 0.0;
            try {
                amount = float(qtys[n].strip());
                cost = float(prices[n].strip()) if it.match_id == "" else it.price;
            } except Exception {
                save_problem = "Check the quantity and price of "
                    + it.name
                    + ": they must be numbers.";
                return;
            }
            if amount != amount or cost != cost or qtys[n].strip() == "" {
                save_problem = "Check the quantity and price of "
                    + it.name
                    + ": they must be numbers.";
                return;
            }
            final = final + [
                DraftItem(
                    name=it.name,
                    qty=amount,
                    unit=it.unit,
                    match_id=it.match_id,
                    price=cost,
                    allergens=it.allergens,
                ),
            ];
        }
        saving = True;
        try {
            made: RecipeSummary = await save_draft(
                RecipeDraft(
                    name=name, servings=count, steps=steps_text.split("\n"), items=final, error=""
                ),
            );
            saving = False;
            navigate("/recipe/" + made.id);
            return;
        } except RemoteError as err {
            save_problem = err.detail;
        }
        saving = False;
    }

    if not reviewing {
        return <div className="page">
            <div className="page-head">
                <div>
                    <h1>Import a recipe</h1>
                    <p
                        className="muted"
                    >Paste a recipe as plain text. AI reads it, matches what's already in your larder, and you review it before it's saved.</p>
                </div>
            </div>
            <form className="card stack" onSubmit={submit}>
                <label className="field">Recipe text
                    <textarea
                        name="recipe"
                        rows={14}
                        disabled={reading}
                        placeholder="Pancakes\nMakes 4\n\n200 g plain flour\n2 eggs\n300 ml milk\n\n1. Whisk everything together.\n2. Fry in a hot pan."
                        value={text}
                        onInput={lambda (e: any) { text = e.target.value; }}
                    /></label>
                <ErrorBox
                    message={problem}
                    onRetry={read if problem != "" and text.strip() != "" else None}
                />
                {<Spinner label="AI is reading your recipe… this can take up to a minute." />
                    if reading
                    else None}
                <div className="row">
                    <button className="btn ai" type="submit" disabled={reading}>
                        {"Reading…" if reading else "✨ Read with AI"}
                    </button>
                </div>
            </form>
        </div>;
    }

    new_count = len([it for it in items if it.match_id == ""]);

    return <div className="page">
        <div className="page-head">
            <div>
                <h1>Review the recipe</h1>
                <p className="muted">Check what AI read before saving. {len(items)
                        - new_count} ingredients matched your larder; {new_count} will be added to it.</p>
            </div>
            <button
                className="btn ghost"
                onClick={lambda { reviewing = False; }}
            >← Back to the text</button>
        </div>
        <form className="stack" onSubmit={save}>
            <section className="card stack">
                <div className="row">
                    <label className="field" style={{"flex": "3"}}>Name
                        <input
                            name="name"
                            value={name}
                            onInput={lambda (e: any) { name = e.target.value; }}
                        /></label>
                    <label className="field">Servings
                        <input
                            name="servings"
                            inputMode="numeric"
                            value={servings}
                            onInput={lambda (e: any) { servings = e.target.value; }}
                        /></label>
                </div>
                <label className="field">Steps, one per line
                    <textarea
                        rows={8}
                        value={steps_text}
                        onInput={lambda (e: any) { steps_text = e.target.value; }}
                    /></label>
            </section>
            <section className="card">
                <h2>Ingredients <span className="count">{len(items)}</span></h2>
                {[
                    <div key={n} className="review-item">
                        <label className="field">
                            {<span>Ingredient <span className="badge-new">NEW</span></span>
                                if it.match_id == ""
                                else "Ingredient (in your larder)"}
                            <input
                                value={it.name}
                                disabled={it.match_id != ""}
                                onInput={lambda (e: any) { rename(n, e.target.value); }}
                            />
                        </label>
                        <label className="field">Quantity
                            <input
                                inputMode="decimal"
                                value={qtys[n]}
                                onInput={lambda (e: any) { set_qty(n, e.target.value); }}
                            /></label>
                        <label className="field">Unit
                            <select
                                value={it.unit}
                                disabled={it.match_id != ""}
                                onChange={lambda (e: any) { set_unit(n, e.target.value); }}
                            >
                                {[<option key={u} value={u}>{u}</option> for u in UNITS]}
                            </select></label>
                        <label className="field">Match
                            <select
                                value={it.match_id}
                                onChange={lambda (e: any) { pick_match(n, e.target.value); }}
                            >
                                <option value="">New ingredient</option>
                                {[
                                    <option key={s.id} value={s.id}>{s.name} ({s.unit})</option>
                                    for s in stock
                                ]}
                            </select></label>
                        <button
                            type="button"
                            className="btn ghost small"
                            aria-label={"Remove " + it.name}
                            onClick={lambda { drop(n); }}
                        >✕</button>
                        {<div className="row" style={{"gridColumn": "1 / -1"}}>
                            <label
                                className="field"
                                style={{"maxWidth": "11rem"}}
                            >Price per {it.unit} ($)
                                <input
                                    inputMode="decimal"
                                    value={prices[n]}
                                    onInput={lambda (e: any) { set_price(n, e.target.value); }}
                                /></label>
                            <div className="chips">
                                {[
                                    <label
                                        key={a}
                                        className={"chip toggle on" if a in it.allergens else "chip toggle"}
                                    >
                                        <input
                                            type="checkbox"
                                            checked={a in it.allergens}
                                            onChange={lambda { toggle(n, a); }}
                                        />
                                        {a}
                                    </label>
                                    for a in ALLERGENS
                                ]}
                            </div>
                        </div>
                            if it.match_id == ""
                            else None}
                    </div>
                    for (n, it) in enumerate(items)
                ]}
            </section>
            <ErrorBox message={save_problem} />
            <div className="row">
                <button className="btn primary" type="submit" disabled={saving}>
                    {"Saving…" if saving else "Save recipe"}
                </button>
                <button
                    className="btn ghost"
                    type="button"
                    onClick={lambda {
                        reviewing = False;
                        items = [];
                    }}
                >Discard</button>
            </div>
        </form>
    </div>;
}
