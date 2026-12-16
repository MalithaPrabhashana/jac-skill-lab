impl page -> JsxPage {
    has text: str = "";
    has reading: bool = False;
    has read_error: str = "";
    has reviewing: bool = False;
    has name: str = "";
    has servings: str = "4";
    has steps: str = "";
    has items: list[DraftItem] = [];
    has qtys: list[str] = [];
    has prices: list[str] = [];
    has saving: bool = False;
    has save_error: str = "";
    has save_retry: bool = False;

    async def read {
        if text.strip() == "" {
            read_error = "Paste a recipe first.";
            return;
        }
        reading = True;
        read_error = "";
        try {
            answer = await parse_recipe(text);
            if answer.ok and answer.draft is not None {
                d = answer.draft;
                name = d.name;
                servings = str(d.servings);
                steps = "\n".join(d.steps);
                items = d.items;
                qtys = [amount(i.quantity) for i in d.items];
                prices = [str(i.price) for i in d.items];
                reviewing = True;
                save_error = "";
            } else {
                read_error = answer.error;
            }
        } except RemoteError as err {
            read_error = f"Couldn't reach Larder's server: {err.detail}";
        }
        reading = False;
    }

    async def submit_read(e: any) {
        e.preventDefault();
        await read();
    }

    def set_qty(idx: int, v: str) {
        qtys = [v if n == idx else q for (n, q) in enumerate(qtys)];
    }

    def set_price(idx: int, v: str) {
        prices = [v if n == idx else p for (n, p) in enumerate(prices)];
    }

    def set_item(idx: int, it: DraftItem) {
        items = [it if n == idx else x for (n, x) in enumerate(items)];
    }

    def rename(idx: int, v: str) {
        x = items[idx];
        set_item(
            idx,
            DraftItem(
                name=v,
                quantity=x.quantity,
                unit=x.unit,
                ingredient_id=x.ingredient_id,
                is_new=x.is_new,
                price=x.price,
                allergens=x.allergens,
            ),
        );
    }

    def reunit(idx: int, v: str) {
        x = items[idx];
        set_item(
            idx,
            DraftItem(
                name=x.name,
                quantity=x.quantity,
                unit=v,
                ingredient_id=x.ingredient_id,
                is_new=x.is_new,
                price=x.price,
                allergens=x.allergens,
            ),
        );
    }

    def flip_allergen(idx: int, a: str) {
        x = items[idx];
        now = [y for y in x.allergens if y != a] if a in x.allergens else x.allergens + [a];
        set_item(
            idx,
            DraftItem(
                name=x.name,
                quantity=x.quantity,
                unit=x.unit,
                ingredient_id=x.ingredient_id,
                is_new=x.is_new,
                price=x.price,
                allergens=now,
            ),
        );
    }

    def drop_item(idx: int) {
        items = [x for (n, x) in enumerate(items) if n != idx];
        qtys = [q for (n, q) in enumerate(qtys) if n != idx];
        prices = [p for (n, p) in enumerate(prices) if n != idx];
    }

    def start_over {
        reviewing = False;
        items = [];
        save_error = "";
    }

    async def save {
        count = parseInt(servings);
        if name.strip() == "" {
            save_error = "Give the recipe a name.";
            save_retry = False;
            return;
        }
        if isNaN(count) or count < 1 {
            save_error = "Servings must be a whole number of at least 1.";
            save_retry = False;
            return;
        }
        built: list[DraftItem] = [];
        for (n, x) in enumerate(items) {
            q = parseFloat(qtys[n]);
            p = parseFloat(prices[n]);
            if isNaN(q) or q <= 0 {
                save_error = f"Give {x.name or 'every ingredient'} a quantity greater than 0.";
                save_retry = False;
                return;
            }
            if isNaN(p) or p < 0 {
                save_error = f"Give {x.name or 'every ingredient'} a price of 0 or more.";
                save_retry = False;
                return;
            }
            built.append(
                DraftItem(
                    name=x.name,
                    quantity=q,
                    unit=x.unit,
                    ingredient_id=x.ingredient_id,
                    is_new=x.is_new,
                    price=p,
                    allergens=x.allergens,
                ),
            );
        }
        saving = True;
        save_error = "";
        try {
            out = await save_draft(
                RecipeDraft(name=name, servings=count, steps=steps.split("\n"), items=built)
            );
            if out.ok {
                navigate("/recipe/" + out.id);
            } else {
                save_error = out.error;
                save_retry = False;
            }
        } except RemoteError as err {
            save_error = f"Couldn't save the recipe: {err.detail}";
            save_retry = True;
        }
        saving = False;
    }

    async def submit_save(e: any) {
        e.preventDefault();
        await save();
    }

    fresh = len([x for x in items if x.is_new]);

    if not reviewing {
        return <>
            <div className="page-head">
                <div>
                    <h1>Import a recipe with AI</h1>
                    <p
                    >Paste a recipe from anywhere. AI reads its ingredients, amounts and steps, and matches what's already in your larder. You check it before anything is saved.</p>
                </div>
            </div>
            <form className="card stack" onSubmit={submit_read} aria-label="Paste a recipe">
                <label className="field">Recipe text
                    <textarea
                        rows={14}
                        value={text}
                        disabled={reading}
                        placeholder="Easy pancakes (makes 8)\n\n200 g plain flour\n2 eggs\n300 ml milk\n\n1. Whisk everything together.\n2. Fry ladlefuls in a hot pan."
                        onInput={lambda (e: any) { text = e.target.value; }}
                    /></label>
                <ErrorNote message={read_error} onRetry={read} />
                <div className="row">
                    <button type="submit" disabled={reading}>
                        {"Reading…" if reading else "Read recipe with AI"}
                    </button>
                    {<Loading label="AI is reading your recipe. This takes a few seconds…" />
                        if reading
                        else None}
                </div>
            </form>
        </>;
    }

    return <form className="stack" onSubmit={submit_save} aria-label="Review imported recipe">
        <div className="page-head">
            <div>
                <h1>Review the recipe</h1>
                <p>Check what AI read. {fresh} new {"ingredient"
                        if fresh == 1
                        else "ingredients"} will be added to your larder; the rest are already there.</p>
            </div>
            <button
                type="button"
                className="ghost"
                onClick={lambda { start_over(); }}
            >← Back to the text</button>
        </div>
        <section className="card stack">
            <div className="grid-2">
                <label className="field">Name<input
                        value={name}
                        onInput={lambda (e: any) { name = e.target.value; }}
                    /></label>
                <label className="field">Servings it makes<input
                        type="number"
                        min="1"
                        step="1"
                        value={servings}
                        onInput={lambda (e: any) { servings = e.target.value; }}
                    /></label>
            </div>
        </section>
        <section className="card">
            <h2>Ingredients</h2>
            {<p className="muted">AI found no ingredients.</p> if len(items) == 0 else None}
            {[
                <div key={n} className="draft-item">
                    <label className="field">
                        {<span>Ingredient <span className="tag-new">new</span></span>
                            if x.is_new
                            else <span>Ingredient <span className="chip ok">in larder</span></span>}
                        <input
                            value={x.name}
                            readOnly={not x.is_new}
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
                            value={x.unit}
                            disabled={not x.is_new}
                            onChange={lambda (e: any) { reunit(n, e.target.value); }}
                        >
                            {[<option key={u} value={u}>{u}</option> for u in UNIT_LIST]}
                        </select></label>
                    <label className="field">Price per {x.unit}<input
                            inputMode="decimal"
                            value={prices[n]}
                            readOnly={not x.is_new}
                            onInput={lambda (e: any) { set_price(n, e.target.value); }}
                        /></label>
                    <button
                        type="button"
                        className="danger small"
                        onClick={lambda { drop_item(n); }}
                        aria-label={"Leave out " + x.name}
                    >Leave out</button>
                    <div style={{"gridColumn": "1 / -1"}}>
                        {<div className="checks">
                            {[
                                <label
                                    key={a}
                                    className={"check on" if a in x.allergens else "check"}
                                >
                                    <input
                                        type="checkbox"
                                        checked={a in x.allergens}
                                        onChange={lambda { flip_allergen(n, a); }}
                                    />
                                    {a}
                                </label>
                                for a in ALLERGEN_LIST
                            ]}
                        </div>
                            if x.is_new
                            else <AllergenChips items={x.allergens} />}
                    </div>
                </div>
                for (n, x) in enumerate(items)
            ]}
        </section>
        <section className="card stack">
            <label className="field">Steps <span className="hint">One step per line.</span><textarea
                    rows={8}
                    value={steps}
                    onInput={lambda (e: any) { steps = e.target.value; }}
                /></label>
        </section>
        {<ErrorNote message={save_error} onRetry={save} />
            if save_retry
            else <ErrorNote message={save_error} />}
        <div className="row">
            <button type="submit" disabled={saving}>
                {"Saving…" if saving else "Save recipe"}
            </button>
            <Link to="/recipes" className="button ghost">Cancel</Link>
        </div>
    </form>;
}
