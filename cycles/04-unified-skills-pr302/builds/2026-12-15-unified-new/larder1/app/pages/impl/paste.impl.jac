impl copy_item(x: DraftItem) -> DraftItem {
    return DraftItem(
        name=x.name,
        kind=x.kind,
        match_id=x.match_id,
        quantity=x.quantity,
        unit=x.unit,
        price=x.price,
        allergens=list(x.allergens),
        note=x.note,
    );
}

impl DraftRow(
    item: DraftItem,
    options: list[UseOption],
    onChange: Callable[[DraftItem], None],
    onRemove: Callable[[], None],
) -> JsxElement {
    def pick_match(e: any) {
        value: str = e.target.value;
        c = copy_item(item);
        if value == "" {
            c.kind = "ingredient";
            c.match_id = "";
            if c.unit not in UNITS {
                c.unit = "g";
            }
        } else {
            parts = value.split(":");
            for o in options {
                if o.kind == parts[0] and o.id == parts[1] {
                    c.kind = o.kind;
                    c.match_id = o.id;
                    c.name = o.name;
                    c.unit = o.unit;
                }
            }
        }
        onChange(c);
    }

    def set_name(e: any) {
        c = copy_item(item);
        c.name = e.target.value;
        onChange(c);
    }

    def set_qty(e: any) {
        c = copy_item(item);
        value = parseFloat(e.target.value);
        c.quantity = 0.0 if isNaN(value) else value;
        onChange(c);
    }

    def set_unit(e: any) {
        c = copy_item(item);
        c.unit = e.target.value;
        onChange(c);
    }

    def set_price(e: any) {
        c = copy_item(item);
        value = parseFloat(e.target.value);
        c.price = 0.0 if isNaN(value) else value;
        onChange(c);
    }

    def set_allergens(v: list[str]) {
        c = copy_item(item);
        c.allergens = v;
        onChange(c);
    }

    is_new = item.match_id == "";
    current = "" if is_new else item.kind + ":" + item.match_id;
    ingredient_opts = [o for o in options if o.kind == "ingredient"];
    recipe_opts = [o for o in options if o.kind == "recipe"];

    return <div className={"draft-row card inset" + (" is-new" if is_new else "")}>
        <div className="draft-head">
            {<span className="badge new">new ingredient</span>
                if is_new
                else <span className={"badge " + item.kind}>
                    {"in your larder" if item.kind == "ingredient" else "your recipe"}
                </span>}
            {<span className="muted note">“{item.note}”</span> if item.note != "" else None}
            <button
                type="button"
                className="btn ghost small danger push"
                onClick={onRemove}
            >Remove</button>
        </div>
        <div className="draft-grid">
            <label className="field">
                <span>Larder match</span>
                <select value={current} onChange={pick_match}>
                    <option value="">➕ Add as a new ingredient</option>
                    <optgroup label="Your ingredients">
                        {[
                            <option
                                key={o.id}
                                value={"ingredient:" + o.id}
                            >{o.name} ({o.unit})</option>
                            for o in ingredient_opts
                        ]}
                    </optgroup>
                    <optgroup label="Your recipes">
                        {[
                            <option key={o.id} value={"recipe:" + o.id}>{o.name}</option>
                            for o in recipe_opts
                        ]}
                    </optgroup>
                </select>
            </label>
            {<label className="field">
                <span>Name</span>
                <input value={item.name} onInput={set_name} />
            </label>
                if is_new
                else None}
            <label className="field">
                <span>Quantity</span>
                <div className="row nowrap">
                    <input
                        type="number"
                        min="0"
                        step="any"
                        value={String(item.quantity)}
                        onInput={set_qty}
                    />
                    {<select
                        className="unit-select"
                        value={item.unit}
                        onChange={set_unit}
                        aria-label="Unit"
                    >{[<option key={u} value={u}>{u}</option> for u in UNITS]}</select>
                        if is_new
                        else <span className="muted unit">{item.unit}</span>}
                </div>
            </label>
            {<label className="field">
                <span>Price per {item.unit} <em className="muted">(AI estimate)</em></span>
                <input
                    type="number"
                    min="0"
                    step="any"
                    value={String(item.price)}
                    onInput={set_price}
                />
            </label>
                if is_new
                else None}
        </div>
        {<div className="field">
            <span>Allergens</span>
            <AllergenPicker value={item.allergens} onChange={set_allergens} />
        </div>
            if is_new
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
    has options: list[UseOption] = [];
    has save_error: str = "";
    has saving: bool = False;

    async def read_it {
        if text.strip() == "" {
            read_error = "Paste a recipe first.";
            return;
        }
        reading = True;
        read_error = "";
        draft = None;
        try {
            result: ParseResult = await parse_recipe(text);
            if result.ok and result.draft is not None {
                d: DraftRecipe = result.draft;
                options = await use_options();
                draft = d;
                name = d.name;
                servings = String(d.servings);
                steps = "\n".join(d.steps);
                items = d.items;
                save_error = "";
            } else {
                read_error = result.error;
            }
        } except RemoteError as err {
            read_error = "Could not reach Larder: " + err.detail;
        }
        reading = False;
    }

    async def submit_text(e: any) {
        e.preventDefault();
        await read_it();
    }

    def change_item(idx: int, next: DraftItem) {
        items = [next if n == idx else x for (n, x) in enumerate(items)];
    }

    def remove_item(idx: int) {
        items = [x for (n, x) in enumerate(items) if n != idx];
    }

    def add_item {
        items = items + [
            DraftItem(
                name="",
                kind="ingredient",
                match_id="",
                quantity=1.0,
                unit="g",
                price=0.0,
                allergens=[],
                note="",
            ),
        ];
    }

    async def save(e: any) {
        e.preventDefault();
        count = parseInt(servings);
        if isNaN(count) or count < 1 {
            save_error = "Servings must be a whole number of 1 or more.";
            return;
        }
        for it in items {
            if it.name.strip() == "" {
                save_error = "Every ingredient needs a name.";
                return;
            }
        }
        saving = True;
        save_error = "";
        try {
            made: RecipeSummary = await save_draft(
                DraftRecipe(name=name, servings=count, steps=steps.split("\n"), items=items)
            );
            navigate("/recipe/" + made.id);
        } except RemoteError as err {
            save_error = err.detail;
        }
        saving = False;
    }

    def start_over {
        draft = None;
        items = [];
        save_error = "";
    }

    new_count = len([x for x in items if x.match_id == ""]);

    return <section className="page">
        <div className="page-head">
            <h1>Paste a recipe</h1>
            <p
                className="muted"
            >Paste a recipe from anywhere. AI reads it into ingredients, quantities and steps, matches what is already in your larder, and you check it before anything is saved.</p>
        </div>
        {<form className="card form" onSubmit={submit_text}>
            <label className="field">
                <span>Recipe text</span>
                <textarea
                    name="recipe-text"
                    rows={12}
                    placeholder="Pancakes (serves 4)\n\n200 g plain flour\n2 eggs\n300 ml milk\n\n1. Whisk everything together.\n2. Fry ladlefuls in a hot pan."
                    value={text}
                    disabled={reading}
                    onInput={lambda (e: any) { text = e.target.value; }}
                />
            </label>
            {<Loading label="AI is reading your recipe… this can take up to a minute." />
                if reading
                else None}
            <Notice message={read_error} onRetry={read_it if text.strip() != "" else None} />
            <div className="actions">
                <button className="btn primary" type="submit" disabled={reading}>
                    {"Reading…" if reading else "✨ Read with AI"}
                </button>
            </div>
        </form>
            if draft is None
            else <form className="card form" onSubmit={save}>
                <div className="row between">
                    <h2>Review before saving</h2>
                    <button
                        type="button"
                        className="btn ghost small"
                        onClick={start_over}
                    >← Back to the text</button>
                </div>
                <p className="notice info">
                    {f"AI matched {len(items) - new_count} of {len(items)} items to your larder. "
                        f"{new_count} new ingredient(s) will be added to your larder when you save."
                        if len(items) > 0
                        else "AI found no ingredients. Add them below."}
                </p>
                <div className="grid-2">
                    <label className="field">
                        <span>Name</span>
                        <input
                            name="draft-name"
                            value={name}
                            onInput={lambda (e: any) { name = e.target.value; }}
                        />
                    </label>
                    <label className="field">
                        <span>Servings it makes</span>
                        <input
                            name="draft-servings"
                            type="number"
                            min="1"
                            step="1"
                            value={servings}
                            onInput={lambda (e: any) { servings = e.target.value; }}
                        />
                    </label>
                </div>
                <h3>Ingredients</h3>
                <div className="stack">
                    {[
                        <DraftRow
                            key={n}
                            item={it}
                            options={options}
                            onChange={lambda (next: DraftItem) { change_item(n, next); }}
                            onRemove={lambda { remove_item(n); }}
                        />
                        for (n, it) in enumerate(items)
                    ]}
                </div>
                <div className="actions">
                    <button
                        type="button"
                        className="btn small"
                        onClick={add_item}
                    >+ Add an ingredient</button>
                </div>
                <label className="field top-gap">
                    <span>Steps <em className="muted">(one per line)</em></span>
                    <textarea
                        rows={8}
                        value={steps}
                        onInput={lambda (e: any) { steps = e.target.value; }}
                    />
                </label>
                <Notice message={save_error} />
                <div className="actions">
                    <button className="btn primary" type="submit" disabled={saving}>
                        {"Saving…" if saving else "Save recipe"}
                    </button>
                    <button
                        type="button"
                        className="btn ghost"
                        onClick={start_over}
                    >Discard</button>
                </div>
            </form>}
    </section>;
}
