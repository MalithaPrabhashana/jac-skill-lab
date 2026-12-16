impl edited(
    it: DraftItem, name: str, quantity: float, unit: str, price: float, allergens: list[str]
) -> DraftItem {
    return DraftItem(
        kind=it.kind,
        name=name,
        existing_id=it.existing_id,
        quantity=quantity,
        unit=unit,
        price=price,
        allergens=allergens,
        note=it.note,
    );
}

impl ItemRow(item: DraftItem, onChange: any, onRemove: any) -> JsxElement {
    has q: str = qty(item.quantity);
    has p: str = str(item.price);
    has bad: str = "";

    def set_q(text: str) {
        q = text;
        try {
            v = float(text.strip());
            bad = "";
            onChange(edited(item, item.name, v, item.unit, item.price, item.allergens));
        } except Exception {
            bad = "Enter a number";
        }
    }

    def set_p(text: str) {
        p = text;
        try {
            v = float(text.strip());
            bad = "";
            onChange(edited(item, item.name, item.quantity, item.unit, v, item.allergens));
        } except Exception {
            bad = "Enter a price";
        }
    }

    is_new = item.kind == "ingredient" and item.existing_id == "";
    tag = "Your recipe" if item.kind == "recipe" else ("New" if is_new else "In larder");

    return <div className="card" style={{"padding": "0.75rem 0.9rem", "marginBottom": "0.6rem"}}>
        <div className="row" style={{"alignItems": "flex-end"}}>
            <label className="field" style={{"flex": "3", "minWidth": "10rem"}}>
                <span>Name <span className={"badge new" if is_new else "badge"}>{tag}</span></span>
                {<input
                    value={item.name}
                    aria-label="Ingredient name"
                    onInput={lambda (e: any) { onChange(edited(item, e.target.value, item.quantity, item.unit, item.price, item.allergens)); }}
                />
                    if is_new
                    else <input value={item.name} aria-label="Ingredient name" disabled />}
            </label>
            <label className="field">Quantity
                <input
                    inputMode="decimal"
                    value={q}
                    aria-label={"Quantity of " + item.name}
                    onInput={lambda (e: any) { set_q(e.target.value); }}
                /></label>
            <label className="field">Unit
                {<select
                    value={item.unit}
                    onChange={lambda (e: any) { onChange(edited(item, item.name, item.quantity, e.target.value, item.price, item.allergens)); }}
                >{[<option key={u} value={u}>{u}</option> for u in UNITS]}</select>
                    if is_new
                    else <input value={item.unit} disabled />}</label>
            {<label className="field">Price per {item.unit}<input
                    inputMode="decimal"
                    value={p}
                    onInput={lambda (e: any) { set_p(e.target.value); }}
                /></label>
                if is_new
                else None}
            <button type="button" className="small danger" onClick={onRemove}>Remove</button>
        </div>
        {<div className="stack" style={{"gap": "0.3rem", "marginTop": "0.6rem"}}>
            <span className="muted small-text">Allergens</span>
            <AllergenPicker
                chosen={item.allergens}
                options={ALLERGENS}
                onChange={lambda (picked: list[str]) { onChange(edited(item, item.name, item.quantity, item.unit, item.price, picked)); }}
            />
        </div>
            if is_new
            else <div className="row small-text" style={{"marginTop": "0.4rem"}}>
                <AllergenChips allergens={item.allergens} none="No allergens" />
                {<span className="muted">· {item.note}</span>
                    if item.note != "" and item.note != "In your larder"
                    else None}
            </div>}
        {<p className="small-text" style={{"color": "var(--danger)", "margin": "0.4rem 0 0"}}>
            {bad}
        </p>
            if bad != ""
            else None}
    </div>;
}

impl page -> JsxPage {
    has text: str = "";
    has reading: bool = False;
    has read_error: str = "";
    has draft: DraftRecipe | None = None;
    has name: str = "";
    has servings: str = "4";
    has steps: str = "";
    has items: list[DraftItem] = [];
    has saving: bool = False;
    has save_error: str = "";
    has batch: int = 0;

    async def read {
        read_error = "";
        if len(text.strip()) < 20 {
            read_error = "Paste a whole recipe first: what it uses and how to make it.";
            return;
        }
        reading = True;
        try {
            got = await draft_recipe(text);
            draft = got;
            name = got.name;
            servings = str(got.servings);
            steps = "\n".join(got.steps);
            items = got.items;
            batch = batch + 1;
        } except RemoteError as e {
            read_error = problem(e);
        }
        reading = False;
    }

    async def submit_read(e: any) {
        e.preventDefault();
        await read();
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
        if len(items) == 0 {
            save_error = "The recipe uses nothing. Keep at least one ingredient.";
            return;
        }
        for it in items {
            if it.quantity <= 0.0 {
                save_error = f"Give '{it.name}' a quantity more than zero.";
                return;
            }
        }
        saving = True;
        try {
            made = await save_draft(
                DraftRecipe(name=name, servings=count, steps=steps.split("\n"), items=items)
            );
            saving = False;
            navigate("/recipe/" + made.id);
        } except RemoteError as e {
            save_error = problem(e);
            saving = False;
        }
    }

    def start_over {
        draft = None;
        items = [];
        save_error = "";
        read_error = "";
    }

    new_count = len([i for i in items if i.kind == "ingredient" and i.existing_id == ""]);

    return <div>
        <div className="page-head">
            <div>
                <h1>Import a recipe with AI</h1>
                <p
                    className="sub"
                >Paste a recipe as plain text. AI turns it into ingredients, quantities and steps, matching what is already in your larder. You review it before it is saved.</p>
            </div>
        </div>
        {<div className="card">
            <form className="stack" onSubmit={submit_read}>
                <label className="field">Recipe text
                        <textarea
                        name="recipe-text"
                        rows={12}
                        value={text}
                        disabled={reading}
                        placeholder="Paste a recipe here: its name, ingredients with amounts, and the method."
                        onInput={lambda (e: any) { text = e.target.value; }}
                    /></label>
                {<Loading text="AI is reading your recipe… this can take a few seconds." />
                    if reading
                    else None}
                {<ErrorBox message={read_error} onRetry={read} />
                    if read_error != "" and not reading
                    else None}
                <div className="spread">
                    <button
                        type="button"
                        className="ghost small"
                        onClick={lambda { text = SAMPLE; }}
                        disabled={reading}
                    >Use an example</button>
                    <button className="primary" type="submit" disabled={reading}>
                        {"Reading…" if reading else "✨ Read with AI"}
                    </button>
                </div>
            </form>
        </div>
            if draft is None
            else <div>
                <div className="notice" style={{"marginBottom": "1rem"}}>
                    Review what AI read. {new_count} new {"ingredient"
                        if new_count == 1
                        else "ingredients"} will be added to your larder: check their unit, price and allergens.
                </div>
                <div className="grid-side">
                    <div>
                        <h2>Uses ({len(items)})</h2>
                        {[
                            <ItemRow
                                key={str(batch) + "-" + str(n) + "-" + it.kind + (it.existing_id or it.name)}
                                item={it}
                                onChange={lambda (changed: DraftItem) { items = [changed if m == n else x for (m, x) in enumerate(items)]; }}
                                onRemove={lambda { items = [x for (m, x) in enumerate(items) if m != n]; }}
                            />
                            for (n, it) in enumerate(items)
                        ]}
                        {<p
                            className="empty"
                        >Nothing left. Start over or keep at least one ingredient.</p>
                            if len(items) == 0
                            else None}
                    </div>
                    <div className="card">
                        <h2>Recipe</h2>
                        <div className="stack">
                            <label className="field">Name
                                <input
                                    name="draft-name"
                                    value={name}
                                    onInput={lambda (e: any) { name = e.target.value; }}
                                /></label>
                            <label className="field">Servings
                                <input
                                    name="draft-servings"
                                    inputMode="numeric"
                                    value={servings}
                                    onInput={lambda (e: any) { servings = e.target.value; }}
                                /></label>
                            <label className="field">Steps, one per line
                                <textarea
                                    name="draft-steps"
                                    rows={8}
                                    value={steps}
                                    onInput={lambda (e: any) { steps = e.target.value; }}
                                /></label>
                            {<ErrorBox message={save_error} onRetry={save} retry="Try again" />
                                if save_error != ""
                                else None}
                            <div className="row end">
                                <button
                                    type="button"
                                    onClick={start_over}
                                    disabled={saving}
                                >Start over</button>
                                <button className="primary" onClick={save} disabled={saving}>
                                    {"Saving…" if saving else "Save recipe"}
                                </button>
                            </div>
                        </div>
                    </div>
                </div>
            </div>}
    </div>;
}
