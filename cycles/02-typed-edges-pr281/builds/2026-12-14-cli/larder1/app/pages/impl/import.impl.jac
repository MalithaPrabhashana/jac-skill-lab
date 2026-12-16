impl copy_item(
    it: DraftItem,
    name: str | None = None,
    quantity: float | None = None,
    unit: str | None = None,
    kind: str | None = None,
    target_id: str | None = None,
    price: float | None = None,
    allergens: list[str] | None = None,
) -> DraftItem {
    return DraftItem(
        name=it.name if name is None else name,
        quantity=it.quantity if quantity is None else quantity,
        unit=it.unit if unit is None else unit,
        kind=it.kind if kind is None else kind,
        target_id=it.target_id if target_id is None else target_id,
        price=it.price if price is None else price,
        allergens=it.allergens if allergens is None else allergens,
        source=it.source,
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
    has items: list[DraftItem] = [];
    has ingredients: list[IngredientView] = [];
    has recipes: list[RecipeSummary] = [];
    has saving: bool = False;
    has save_error: str = "";

    async def read_it {
        if text.strip() == "" {
            read_error = "Paste a recipe first.";
            return;
        }
        reading = True;
        read_error = "";
        try {
            ings: list[IngredientView] = await list_ingredients();
            ingredients = ings;
            recs: list[RecipeSummary] = await list_recipes();
            recipes = recs;
            got: DraftResult = await parse_recipe(text);
            if got.ok and got.draft is not None {
                d = got.draft;
                name = d.name;
                servings = str(d.servings);
                steps = "\n".join(d.steps);
                items = d.items;
                drafted = True;
                save_error = "";
            } else {
                read_error = got.error;
            }
        } except RemoteError as err {
            read_error = f"Couldn't reach Larder: {err.detail}";
        }
        reading = False;
    }

    async def submit(e: any) {
        e.preventDefault();
        await read_it();
    }

    def change(i: int, it: DraftItem) {
        items = [it if j == i else x for (j, x) in enumerate(items)];
    }

    def drop(i: int) {
        items = [x for (j, x) in enumerate(items) if j != i];
    }

    def add_line {
        items = items + [DraftItem(name="", quantity=1.0, unit="g", kind="new")];
    }

    def pick(i: int, it: DraftItem, value: str) {
        if value == "new" {
            change(
                i,
                copy_item(
                    it,
                    kind="new",
                    target_id="",
                    unit="g" if it.unit not in ["g", "ml", "piece"] else it.unit,
                ),
            );
            return;
        }
        if value.startswith("i:") {
            found = [x for x in ingredients if x.id == value[2:]];
            if len(found) > 0 {
                change(
                    i,
                    copy_item(
                        it,
                        kind="ingredient",
                        target_id=found[0].id,
                        unit=found[0].unit,
                        name=found[0].name,
                    ),
                );
            }
            return;
        }
        found_r = [x for x in recipes if x.id == value[2:]];
        if len(found_r) > 0 {
            change(
                i,
                copy_item(
                    it,
                    kind="recipe",
                    target_id=found_r[0].id,
                    unit="servings",
                    name=found_r[0].name,
                ),
            );
        }
    }

    async def save {
        count = parseInt(servings);
        if isNaN(count) or count < 1 {
            save_error = "Servings must be a whole number of at least 1.";
            return;
        }
        saving = True;
        save_error = "";
        try {
            done: Outcome = await save_draft(
                RecipeDraft(name=name, servings=count, steps=steps.split("\n"), items=items)
            );
            if done.ok {
                navigate("/recipe/" + done.id);
            } else {
                save_error = done.error;
            }
        } except RemoteError as err {
            save_error = f"Couldn't save: {err.detail}";
        }
        saving = False;
    }

    def start_over {
        drafted = False;
        items = [];
        save_error = "";
    }

    def choice_of(it: DraftItem) -> str {
        if it.kind == "ingredient" {
            return "i:" + it.target_id;
        }
        if it.kind == "recipe" {
            return "r:" + it.target_id;
        }
        return "new";
    }

    new_count = len([x for x in items if x.kind == "new"]);
    if not drafted {
        return <section className="page">
            <div className="page-head">
                <h1>Paste a recipe</h1>
                <p
                    className="muted"
                >Paste a recipe from anywhere. AI reads its ingredients, quantities and steps, matches what's already in your larder, and you check it before it's saved.</p>
            </div>
            <form className="card stack" onSubmit={submit}>
                <label className="field">Recipe text
                    <textarea
                        rows={14}
                        value={text}
                        disabled={reading}
                        placeholder="Pancakes (serves 4)\n\n200g plain flour\n2 eggs\n300ml milk\n1 tbsp butter, melted\n\nWhisk the flour, eggs and milk into a smooth batter. Rest 30 minutes. Fry in butter."
                        onInput={lambda (e: any) { text = e.target.value; }}
                    /></label>
                {<Spinner label="Reading your recipe with AI… this can take up to a minute." />
                    if reading
                    else None}
                {<ErrorBox message={read_error} onRetry={read_it} />
                    if read_error != "" and not reading
                    else None}
                <div className="row">
                    <button type="submit" className="btn primary" disabled={reading}>
                        {"Reading…" if reading else "✨ Read with AI"}
                    </button>
                </div>
            </form>
        </section>;
    }
    return <section className="page">
        <div className="page-head">
            <h1>Review the recipe</h1>
            <p
                className="muted"
            >Check what AI read. Nothing is saved until you press Save.{f" {new_count} new "
                    f"ingredient{'' if new_count == 1 else 's'} will be added to your larder."
                    if new_count > 0
                    else ""}</p>
        </div>
        <div className="card stack">
            <div className="row wrap">
                <label className="field grow">Name
                    <input
                        value={name}
                        onInput={lambda (e: any) { name = e.target.value; }}
                    /></label>
                <label className="field">Servings
                    <input
                        type="number"
                        min="1"
                        value={servings}
                        onInput={lambda (e: any) { servings = e.target.value; }}
                    /></label>
            </div>
            <label className="field">Steps, one per line
                <textarea
                    rows={6}
                    value={steps}
                    onInput={lambda (e: any) { steps = e.target.value; }}
                /></label>
        </div>
        <div className="card stack">
            <h2>Uses</h2>
            {<p className="empty">No ingredients. Add a line below.</p>
                if len(items) == 0
                else None}
            <div>
                {[
                    <div key={str(i)} className="draft-item">
                        {<span className="source-line">From the text: “{it.source}”</span>
                            if it.source != ""
                            else None}
                        <label className="field">Quantity
                            <input
                                inputMode="decimal"
                                defaultValue={amount(it.quantity)}
                                key={"q" + str(i) + str(it.quantity)}
                                onBlur={lambda (e: any) { change(i, copy_item(it, quantity=parseFloat(e.target.value) if not isNaN(parseFloat(e.target.value)) else 0.0)); }}
                            /></label>
                        <label className="field">Unit
                            {<select
                                value={it.unit}
                                onChange={lambda (e: any) { change(i, copy_item(it, unit=e.target.value)); }}
                            >
                                <option value="g">g</option>
                                <option value="ml">ml</option>
                                <option value="piece">piece</option>
                            </select>
                                if it.kind == "new"
                                else <input value={it.unit} disabled />}</label>
                        <label className="field">Is
                            <select
                                value={choice_of(it)}
                                onChange={lambda (e: any) { pick(i, it, e.target.value); }}
                            >
                                <option value="new">A new ingredient</option>
                                <optgroup label="In your larder">
                                    {[
                                        <option
                                            key={x.id}
                                            value={"i:" + x.id}
                                        >{x.name} ({x.unit})</option>
                                        for x in ingredients
                                    ]}
                                </optgroup>
                                <optgroup label="Your recipes">
                                    {[
                                        <option
                                            key={x.id}
                                            value={"r:" + x.id}
                                        >{x.name} (servings)</option>
                                        for x in recipes
                                    ]}
                                </optgroup>
                            </select></label>
                        <button
                            className="btn small danger"
                            style={{"marginTop": "22px"}}
                            onClick={lambda { drop(i); }}
                        >Remove</button>
                        {<div className="draft-new">
                            <span className="kind">new</span>
                            <label className="field grow">Name
                                    <input
                                    value={it.name}
                                    onInput={lambda (e: any) { change(i, copy_item(it, name=e.target.value)); }}
                                /></label>
                            <label className="field">Price per {it.unit}<input
                                    inputMode="decimal"
                                    defaultValue={str(it.price)}
                                    key={"p" + str(i) + str(it.price)}
                                    onBlur={lambda (e: any) { change(i, copy_item(it, price=parseFloat(e.target.value) if not isNaN(parseFloat(e.target.value)) else 0.0)); }}
                                /></label>
                            <AllergenPicker
                                picked={it.allergens}
                                onPick={lambda (next: list[str]) { change(i, copy_item(it, allergens=next)); }}
                            />
                        </div>
                            if it.kind == "new"
                            else <span className="source-line">Matched {"your recipe"
                                    if it.kind == "recipe"
                                    else "your larder's"} <b>{it.name}</b></span>}
                    </div>
                    for (i, it) in enumerate(items)
                ]}
            </div>
            <div className="row">
                <button className="btn" onClick={add_line}>Add a line</button>
            </div>
        </div>
        {<div className="error-box" role="alert">{save_error}</div> if save_error != "" else None}
        <div className="row">
            <button className="btn primary" disabled={saving} onClick={save}>
                {"Saving…" if saving else "Save recipe"}
            </button>
            <button className="btn ghost" onClick={start_over}>Back to the text</button>
        </div>
    </section>;
}
