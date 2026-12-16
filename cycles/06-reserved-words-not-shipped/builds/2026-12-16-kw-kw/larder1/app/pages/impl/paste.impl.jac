impl page -> JsxPage {
    has text: str = "";
    has reading: bool = False;
    has read_error: str = "";
    has have_draft: bool = False;
    has d_name: str = "";
    has d_servings: str = "1";
    has d_steps: str = "";
    has items: list[DraftItem] = [];
    has qty_text: list[str] = [];
    has price_text: list[str] = [];
    has larder: list[IngredientView] = [];
    has saving: bool = False;
    has save_error: str = "";

    new_count = len([i for i in items if i.match_id == ""]);

    async can with entry {
        try {
            larder = await list_ingredients();
        } except RemoteError as err {
            larder = [];
        }
    }

    async def read {
        read_error = "";
        if len(text.strip()) < 20 {
            read_error = "Paste a whole recipe: its ingredients and its method.";
            return;
        }
        reading = True;
        try {
            got = await read_pasted(text);
            if got.error != "" {
                read_error = got.error;
            } else {
                d_name = got.draft.name;
                d_servings = str(got.draft.servings);
                d_steps = "\n".join(got.draft.steps);
                items = got.draft.items;
                qty_text = [amount(it.quantity) for it in got.draft.items];
                price_text = [str(it.price) for it in got.draft.items];
                save_error = "";
                have_draft = True;
                fresh = await list_ingredients();
                larder = fresh;
            }
        } except RemoteError as err {
            read_error = err.detail
                or "Couldn't reach Larder. Check your connection and try again.";
        }
        reading = False;
    }

    async def submit_read(e: any) {
        e.preventDefault();
        await read();
    }

    def change(k: int, fresh: DraftItem) {
        items = [fresh if n == k else it for (n, it) in enumerate(items)];
    }

    def copy(it: DraftItem) -> DraftItem {
        return DraftItem(
            name=it.name,
            quantity=it.quantity,
            unit=it.unit,
            match_id=it.match_id,
            price=it.price,
            allergens=it.allergens,
            note=it.note,
        );
    }

    def set_name(k: int, value: str) {
        c = copy(items[k]);
        c.name = value;
        change(k, c);
    }

    def set_qty(k: int, value: str) {
        qty_text = [value if n == k else t for (n, t) in enumerate(qty_text)];
    }

    def set_unit(k: int, value: str) {
        c = copy(items[k]);
        c.unit = value;
        change(k, c);
    }

    def set_price(k: int, value: str) {
        price_text = [value if n == k else t for (n, t) in enumerate(price_text)];
    }

    def set_match(k: int, value: str) {
        c = copy(items[k]);
        c.match_id = value;
        hits = [i for i in larder if i.id == value];
        if len(hits) > 0 {
            c.name = hits[0].name;
            c.unit = hits[0].unit;
            c.price = hits[0].price;
            c.allergens = hits[0].allergens;
            price_text = [str(hits[0].price) if n == k else t for (n, t) in enumerate(price_text)];
        }
        change(k, c);
    }

    def flip_allergen(k: int, a: str) {
        c = copy(items[k]);
        c.allergens = [x for x in c.allergens if x != a] if a in c.allergens else c.allergens + [a];
        change(k, c);
    }

    def drop(k: int) {
        items = [it for (n, it) in enumerate(items) if n != k];
        qty_text = [t for (n, t) in enumerate(qty_text) if n != k];
        price_text = [t for (n, t) in enumerate(price_text) if n != k];
    }

    def start_over {
        have_draft = False;
        items = [];
        save_error = "";
    }

    async def save {
        save_error = "";
        count = parseInt(d_servings);
        if d_name.strip() == "" {
            save_error = "Give the recipe a name.";
            return;
        }
        if isNaN(count) or count < 1 {
            save_error = "Servings must be 1 or more.";
            return;
        }
        if len(items) == 0 {
            save_error = "The recipe needs at least one ingredient.";
            return;
        }
        final: list[DraftItem] = [];
        for (n, it) in enumerate(items) {
            q = parseFloat(qty_text[n]);
            p = parseFloat(price_text[n]);
            if it.name.strip() == "" or isNaN(q) or q <= 0 {
                save_error = "Every ingredient needs a name and a quantity above zero.";
                return;
            }
            if isNaN(p) or p < 0 {
                save_error = f"Give {it.name} a price of zero or more.";
                return;
            }
            c = copy(it);
            c.quantity = q;
            c.price = p;
            final.append(c);
        }
        saving = True;
        try {
            made = await save_draft(
                RecipeDraft(
                    name=d_name,
                    servings=count,
                    steps=[s for s in d_steps.split("\n") if s.strip() != ""],
                    items=final,
                ),
            );
            navigate("/recipe/" + made.id);
        } except RemoteError as err {
            save_error = err.detail or "Couldn't save the recipe. Try again.";
        }
        saving = False;
    }

    def item_row(k: int, it: DraftItem) -> JsxElement {
        matched = it.match_id != "";
        return <div key={str(k)} className="draft-row">
            <label className="field wide-cell">
                <span>Ingredient</span>
                <input
                    value={it.name}
                    disabled={matched}
                    onChange={lambda (e: any) { set_name(k, e.target.value); }}
                />
                <select
                    aria-label="In your larder"
                    value={it.match_id}
                    onChange={lambda (e: any) { set_match(k, e.target.value); }}
                >
                    <option value="">New: add to my larder</option>
                    {[
                        <option key={i.id} value={i.id}>Larder: {i.name} ({i.unit})</option>
                        for i in larder
                    ]}
                </select>
            </label>
            <label className="field">
                <span>Quantity</span>
                <input
                    type="number"
                    min="0"
                    step="any"
                    value={qty_text[k]}
                    onChange={lambda (e: any) { set_qty(k, e.target.value); }}
                />
            </label>
            <label className="field">
                <span>Unit</span>
                <select
                    value={it.unit}
                    disabled={matched}
                    onChange={lambda (e: any) { set_unit(k, e.target.value); }}
                >{[<option key={u} value={u}>{u}</option> for u in UNITS]}</select>
            </label>
            <div className="field wide-cell">
                {<>
                    <span>Price per {it.unit} · allergens</span>
                    <input
                        type="number"
                        min="0"
                        step="any"
                        aria-label={"Price per " + it.unit}
                        value={price_text[k]}
                        onChange={lambda (e: any) { set_price(k, e.target.value); }}
                    />
                    <div className="chips">
                        {[
                            <label
                                key={a}
                                className={"chip toggle on" if a in it.allergens else "chip toggle"}
                            >
                                <input
                                    type="checkbox"
                                    checked={a in it.allergens}
                                    onChange={lambda { flip_allergen(k, a); }}
                                />
                                {a}
                            </label>
                            for a in ALLERGENS
                        ]}
                    </div>
                </>
                    if not matched
                    else <>
                        <span>From your larder</span>
                        <div className="muted small">{unit_price(it.price)} per {it.unit}</div>
                        <div className="chips">
                            {[
                                <span key={a} className="chip allergen">{a}</span>
                                for a in it.allergens
                            ]}
                        </div>
                    </>}
                {<p className="muted small">Note: {it.note}</p> if it.note != "" else None}
            </div>
            <button
                type="button"
                className="btn small danger"
                onClick={lambda { drop(k); }}
                aria-label={"Remove " + it.name}
            >Remove</button>
        </div>;
    }

    return <section className="page">
        <div className="page-head">
            <div>
                <h1>Paste a recipe <span className="ai-badge">AI</span></h1>
                <p
                    className="muted"
                >Paste a recipe from anywhere. AI reads its ingredients, quantities and steps, matches what's already in your larder, and you check it before it's saved.</p>
            </div>
        </div>
        {<form className="card stack" onSubmit={submit_read} aria-label="Pasted recipe">
            <label className="field">
                <span>Recipe text</span>
                <textarea
                    rows={14}
                    value={text}
                    disabled={reading}
                    onChange={lambda (e: any) { text = e.target.value; }}
                    placeholder="Pancakes\nServes 4\n\n200g plain flour\n2 eggs\n300ml milk\n1 tbsp butter\n\nWhisk the flour, eggs and milk into a batter. Melt the butter in a pan and fry ladlefuls until golden."
                ></textarea>
            </label>
            {<Loading label="AI is reading your recipe… this can take up to a minute." />
                if reading
                else None}
            {<Problem message={read_error} retry={read} />
                if read_error != "" and not reading
                else None}
            <div className="actions">
                <button type="submit" className="btn primary" disabled={reading}>
                    {"Reading…" if reading else "Read with AI"}
                </button>
            </div>
        </form>
            if not have_draft
            else None}
        {<div className="stack">
            <div
                className="notice"
                role="status"
            >Check the draft below. Nothing is saved until you press Save recipe.{(
                    " "
                    + str(new_count)
                    + " new ingredient"
                    + ("s" if new_count != 1 else "")
                    + " will be added to your larder."
                )
                    if new_count > 0
                    else ""}</div>
            <div className="card stack">
                <div className="row2">
                    <label className="field">
                        <span>Name</span>
                        <input
                            value={d_name}
                            onChange={lambda (e: any) { d_name = e.target.value; }}
                        />
                    </label>
                    <label className="field">
                        <span>Servings</span>
                        <input
                            type="number"
                            min="1"
                            step="1"
                            value={d_servings}
                            onChange={lambda (e: any) { d_servings = e.target.value; }}
                        />
                    </label>
                </div>
            </div>
            <div className="card">
                <h2>Ingredients</h2>
                {[item_row(k, it) for (k, it) in enumerate(items)]}
                {<p className="muted">No ingredients left.</p> if len(items) == 0 else None}
            </div>
            <div className="card stack">
                <label className="field">
                    <span>Steps, one per line</span>
                    <textarea
                        rows={8}
                        value={d_steps}
                        onChange={lambda (e: any) { d_steps = e.target.value; }}
                    ></textarea>
                </label>
            </div>
            {<Problem message={save_error} retry={save} /> if save_error != "" else None}
            <div className="actions">
                <button type="button" className="btn primary" onClick={save} disabled={saving}>
                    {"Saving…" if saving else "Save recipe"}
                </button>
                <button
                    type="button"
                    className="btn ghost"
                    onClick={start_over}
                    disabled={saving}
                >Start over</button>
            </div>
        </div>
            if have_draft
            else None}
    </section>;
}
