impl DraftRow(
    item: DraftItem, larder: list[IngredientView], onChange: any, onRemove: any
) -> JsxElement {
    def with_match(picked: str) -> DraftItem {
        for i in larder {
            if i.id == picked {
                return DraftItem(
                    name=i.name,
                    qty=item.qty,
                    unit=i.unit,
                    match_id=i.id,
                    price=i.price,
                    allergens=i.allergens,
                );
            }
        }
        return DraftItem(
            name=item.name,
            qty=item.qty,
            unit=item.unit,
            match_id="",
            price=item.price,
            allergens=item.allergens,
        );
    }

    def with_qty(text: str) -> DraftItem {
        value = float(text.strip() or "0");
        return DraftItem(
            name=item.name,
            qty=value if value == value else 0.0,
            unit=item.unit,
            match_id=item.match_id,
            price=item.price,
            allergens=item.allergens,
        );
    }

    def with_allergen(a: str, on: bool) -> DraftItem {
        picked = [x for x in ALLERGENS if (x == a and on) or (x != a and x in item.allergens)];
        return DraftItem(
            name=item.name,
            qty=item.qty,
            unit=item.unit,
            match_id=item.match_id,
            price=item.price,
            allergens=picked,
        );
    }

    is_new = item.match_id == "";
    return <li className={"draft-row new" if is_new else "draft-row"}>
        <div className="draft-main">
            <label className="field grow">
                <span>Ingredient</span>
                {<input
                    value={item.name}
                    onInput={lambda (e: any) { onChange(DraftItem(name=e.target.value, qty=item.qty, unit=item.unit, match_id="", price=item.price, allergens=item.allergens)); }}
                />
                    if is_new
                    else <input value={item.name} readOnly={True} />}
            </label>
            <label className="field">
                <span>In your larder</span>
                <select
                    value={item.match_id}
                    onChange={lambda (e: any) { onChange(with_match(e.target.value)); }}
                >
                    <option value="">New ingredient</option>
                    {[<option key={i.id} value={i.id}>{i.name} ({i.unit})</option> for i in larder]}
                </select>
            </label>
            <label className="field qty-field">
                <span>Quantity</span>
                <span className="qty-with-unit">
                    <input
                        inputMode="decimal"
                        defaultValue={amount(item.qty)}
                        onChange={lambda (e: any) { onChange(with_qty(e.target.value)); }}
                    />
                    {<select
                        aria-label="Unit"
                        value={item.unit}
                        onChange={lambda (e: any) { onChange(DraftItem(name=item.name, qty=item.qty, unit=e.target.value, match_id="", price=item.price, allergens=item.allergens)); }}
                    >{[<option key={u} value={u}>{u}</option> for u in UNITS]}</select>
                        if is_new
                        else <span className="muted">{item.unit}</span>}
                </span>
            </label>
            <button
                type="button"
                className="btn btn-danger-ghost btn-small draft-remove"
                onClick={onRemove}
            >Remove</button>
        </div>
        {<div className="draft-new">
            <span className="tag-new">New</span>
            <label className="field price-field">
                <span>Price per {bulk_label(item.unit)}</span>
                <input
                    inputMode="decimal"
                    defaultValue={amount(item.price * bulk(item.unit))}
                    onChange={lambda (e: any) { onChange(DraftItem(name=item.name, qty=item.qty, unit=item.unit, match_id="", price=float(e.target.value or "0") / bulk(item.unit), allergens=item.allergens)); }}
                />
            </label>
            <div className="chips">
                {[
                    <label
                        key={a}
                        className={"chip-toggle on" if a in item.allergens else "chip-toggle"}
                    >
                        <input
                            type="checkbox"
                            checked={a in item.allergens}
                            onChange={lambda (e: any) { onChange(with_allergen(a, e.target.checked)); }}
                        />
                        {a}
                    </label>
                    for a in ALLERGENS
                ]}
            </div>
        </div>
            if is_new
            else <div className="draft-known">
                <span className="chip chip-ok">in your larder</span>
                {[<span key={a} className="chip">{a}</span> for a in item.allergens]}
            </div>}
    </li>;
}

impl page -> JsxPage {
    has text: str = "";
    has reading: bool = False;
    has problem: str = "";
    has draft: RecipeDraft | None = None;
    has name: str = "";
    has servings: str = "4";
    has steps: str = "";
    has items: list[DraftItem] = [];
    has larder: list[IngredientView] = [];
    has saving: bool = False;
    has saveProblem: str = "";
    has rowKeys: list[str] = [];
    has nextKey: int = 0;

    async def read_it {
        if text.strip() == "" {
            problem = "Paste a recipe first.";
            return;
        }
        reading = True;
        problem = "";
        try {
            reply: DraftReply = await read_pasted_recipe(text);
            larder = await list_ingredients();
            if reply.ok and reply.draft is not None {
                d: RecipeDraft = reply.draft;
                draft = d;
                name = d.name;
                servings = str(d.servings);
                steps = "\n".join(d.steps);
                items = d.items;
                rowKeys = [f"r{n}" for n in range(len(d.items))];
                nextKey = len(d.items);
                saveProblem = "";
            } else {
                problem = reply.error;
            }
        } except RemoteError as err {
            problem = "Couldn't reach Larder: " + err.detail;
        }
        reading = False;
    }

    async def submit(e: any) {
        e.preventDefault();
        await read_it();
    }

    def set_item(at: int, it: DraftItem) {
        items = items[:at] + [it] + items[at + 1:];
    }

    def drop_item(at: int) {
        items = items[:at] + items[at + 1:];
        rowKeys = rowKeys[:at] + rowKeys[at + 1:];
    }

    def add_item {
        items = items + [
            DraftItem(name="", qty=1.0, unit="g", match_id="", price=0.0, allergens=[]),
        ];
        rowKeys = rowKeys + [f"r{nextKey}"];
        nextKey = nextKey + 1;
    }

    async def save {
        count = int(float(servings.strip() or "0"));
        if count < 1 {
            saveProblem = "A recipe makes at least 1 serving.";
            return;
        }
        for it in items {
            if it.name.strip() == "" {
                saveProblem = "Give every ingredient a name, or remove it.";
                return;
            }
            if not (it.qty > 0) {
                saveProblem = f"Give {it.name} a quantity greater than 0.";
                return;
            }
        }
        saving = True;
        saveProblem = "";
        try {
            made = await save_draft(
                RecipeDraft(name=name, servings=count, steps=steps.split("\n"), items=items)
            );
            navigate("/recipe/" + made);
        } except RemoteError as err {
            saveProblem = err.detail;
        }
        saving = False;
    }

    def start_over {
        draft = None;
        items = [];
        problem = "";
    }

    new_count = len([it for it in items if it.match_id == ""]);
    return <section className="page">
        <div className="page-head">
            <div>
                <h1>Paste a recipe</h1>
                <p
                    className="muted"
                >AI reads it into ingredients, quantities and steps. You check everything before it is saved.</p>
            </div>
        </div>
        {<form className="card stack" onSubmit={submit}>
            <label className="field">
                <span>Recipe text</span>
                <textarea
                    rows={14}
                    value={text}
                    disabled={reading}
                    placeholder="Pancakes\nServes 4\n\n200 g plain flour\n2 eggs\n300 ml milk\n1 tbsp butter\n\nWhisk the flour, eggs and milk into a smooth batter…"
                    onInput={lambda (e: any) { text = e.target.value; }}
                ></textarea>
            </label>
            {<Spinner label="Reading your recipe… this can take up to a minute." />
                if reading
                else None}
            {<ErrorBox message={problem} retry={read_it} />
                if problem != "" and not reading
                else None}
            <div className="actions">
                <button type="submit" className="btn btn-primary" disabled={reading}>
                    {"Reading…" if reading else "Read with AI"}
                </button>
            </div>
        </form>
            if draft is None
            else <div className="stack-gap">
                <div className="card stack">
                    <div className="card-head">
                        <h2>Review the recipe</h2>
                        <button
                            type="button"
                            className="btn btn-ghost btn-small"
                            onClick={start_over}
                        >Paste another</button>
                    </div>
                    <div className="form-row">
                        <label className="field grow">
                            <span>Name</span>
                            <input
                                value={name}
                                onInput={lambda (e: any) { name = e.target.value; }}
                            />
                        </label>
                        <label className="field">
                            <span>Servings</span>
                            <input
                                type="number"
                                min="1"
                                value={servings}
                                onInput={lambda (e: any) { servings = e.target.value; }}
                            />
                        </label>
                    </div>
                </div>
                <div className="card stack">
                    <div className="card-head">
                        <h2>Ingredients <span className="count">{len(items)}</span></h2>
                        <span className="muted small">
                            {f"{new_count} new to your larder"
                                if new_count > 0
                                else "All already in your larder"}
                        </span>
                    </div>
                    <ul className="draft-rows">
                        {[
                            <DraftRow
                                key={rowKeys[n] + ":" + it.match_id + ":" + it.unit}
                                item={it}
                                larder={larder}
                                onChange={lambda (x: DraftItem) { set_item(n, x); }}
                                onRemove={lambda { drop_item(n); }}
                            />
                            for (n, it) in enumerate(items)
                        ]}
                    </ul>
                    <div className="actions">
                        <button
                            type="button"
                            className="btn btn-small"
                            onClick={add_item}
                        >Add an ingredient</button>
                    </div>
                </div>
                <div className="card stack">
                    <label className="field">
                        <span>Steps <em className="muted">(one per line)</em></span>
                        <textarea
                            rows={10}
                            value={steps}
                            onInput={lambda (e: any) { steps = e.target.value; }}
                        ></textarea>
                    </label>
                </div>
                {<ErrorBox message={saveProblem} /> if saveProblem != "" else None}
                <div className="actions">
                    <button
                        type="button"
                        className="btn btn-primary"
                        disabled={saving}
                        onClick={save}
                    >{"Saving…" if saving else "Save recipe"}</button>
                    <button
                        type="button"
                        className="btn btn-ghost"
                        onClick={start_over}
                    >Discard</button>
                </div>
            </div>}
    </section>;
}
