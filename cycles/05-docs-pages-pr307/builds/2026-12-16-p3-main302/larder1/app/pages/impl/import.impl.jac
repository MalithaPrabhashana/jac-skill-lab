impl item_with(
    it: DraftItem,
    kind: str | None = None,
    name: str | None = None,
    quantity: float | None = None,
    unit: str | None = None,
    existing_id: str | None = None,
    price: float | None = None,
    allergens: list[str] | None = None,
) -> DraftItem {
    return DraftItem(
        kind=kind if kind is not None else it.kind,
        name=name if name is not None else it.name,
        quantity=quantity if quantity is not None else it.quantity,
        unit=unit if unit is not None else it.unit,
        existing_id=existing_id if existing_id is not None else it.existing_id,
        price=price if price is not None else it.price,
        allergens=allergens if allergens is not None else it.allergens,
        note=it.note,
    );
}

impl match_value(it: DraftItem) -> str {
    if it.existing_id == "" {
        return "new";
    }
    return ("r:" if it.kind == "recipe" else "i:") + it.existing_id;
}

impl page -> JsxPage {
    has text: str = "";
    has reading: bool = False;
    has read_error: str = "";
    has reviewing: bool = False;
    has name: str = "";
    has servings: str = "1";
    has steps_text: str = "";
    has items: list[DraftItem] = [];
    has keys: list[str] = [];
    has larder: list[IngredientInfo] = [];
    has recipes: list[RecipeSummary] = [];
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
            draft = await import_recipe(text);
            if draft.error != "" {
                read_error = draft.error;
            } else {
                larder = await list_ingredients();
                recipes = await list_recipes();
                name = draft.name;
                servings = str(draft.servings);
                steps_text = "\n".join(draft.steps);
                items = draft.items;
                keys = [f"{len(text)}-{n}" for n in range(len(draft.items))];
                save_error = "";
                reviewing = True;
            }
        } except RemoteError as e {
            read_error = "Couldn't reach the AI: " + e.detail;
        }
        reading = False;
    }

    def put(i: int, it: DraftItem) {
        items = items[:i] + [it] + items[i + 1:];
    }

    def rematch(i: int, value: str) {
        it = items[i];
        if value == "new" {
            put(
                i,
                item_with(
                    it,
                    kind="ingredient",
                    existing_id="",
                    unit=it.unit if it.unit in UNITS else "piece",
                ),
            );
            return;
        }
        ref = value[2:];
        if value.startswith("i:") {
            for g in larder {
                if g.id == ref {
                    put(
                        i,
                        item_with(
                            it,
                            kind="ingredient",
                            name=g.name,
                            existing_id=g.id,
                            unit=g.unit,
                            price=g.price,
                            allergens=g.allergens,
                        ),
                    );
                }
            }
            return;
        }
        for r in recipes {
            if r.id == ref {
                put(
                    i,
                    item_with(
                        it,
                        kind="recipe",
                        name=r.name,
                        existing_id=r.id,
                        unit="servings",
                        allergens=r.allergens,
                    ),
                );
            }
        }
    }

    def flip_allergen(i: int, a: str) {
        it = items[i];
        if a in it.allergens {
            put(i, item_with(it, allergens=[x for x in it.allergens if x != a]));
        } else {
            put(i, item_with(it, allergens=it.allergens + [a]));
        }
    }

    def drop(i: int) {
        items = items[:i] + items[i + 1:];
        keys = keys[:i] + keys[i + 1:];
    }

    def start_over {
        reviewing = False;
        items = [];
        save_error = "";
    }

    async def save {
        count = parseInt(servings);
        if isNaN(count) or count < 1 {
            save_error = "A recipe makes at least 1 serving.";
            return;
        }
        saving = True;
        save_error = "";
        try {
            made = await save_draft(
                Draft(name=name, servings=count, steps=steps_text.split("\n"), items=items)
            );
            navigate(f"/recipe/{made.id}");
        } except RemoteError as e {
            save_error = e.detail;
        }
        saving = False;
    }

    new_count = len([it for it in items if it.existing_id == ""]);

    if not reviewing {
        return <div className="page">
            <div className="page-head">
                <h1>Import a recipe</h1>
                <p
                    className="muted"
                >Paste a recipe as plain text. AI reads its ingredients, quantities and steps, matches what is already in your larder, and you review it before anything is saved.</p>
            </div>
            <section className="card stack">
                <label className="field">
                    <span>Recipe text</span>
                    <textarea
                        rows={14}
                        value={text}
                        disabled={reading}
                        placeholder="Paste a recipe here…"
                        onInput={lambda (e: any) { text = e.target.value; }}
                    />
                </label>
                <div className="row center">
                    <button className="btn primary" onClick={read} disabled={reading}>
                        {"Reading…" if reading else "Read with AI"}
                    </button>
                    <button
                        className="btn ghost"
                        type="button"
                        disabled={reading}
                        onClick={lambda {
                            text = EXAMPLE;
                            read_error = "";
                        }}
                    >Use an example</button>
                </div>
                {<Spinner label="AI is reading your recipe. This takes a few seconds…" />
                    if reading
                    else None}
                <ErrorBox message={read_error} onRetry={read} />
            </section>
        </div>;
    }

    return <div className="page">
        <div className="page-head">
            <h1>Review the recipe</h1>
            <p className="muted">
                {f"Check what AI read. {len(items) - new_count} item(s) matched your larder; "
                    f"{new_count} will be added as new ingredients. Nothing is saved until you "
                    f"press Save."}
            </p>
        </div>
        <section className="card stack">
            <div className="row">
                <label className="field grow">
                    <span>Name</span>
                    <input value={name} onInput={lambda (e: any) { name = e.target.value; }} />
                </label>
                <label className="field">
                    <span>Servings</span>
                    <input
                        className="num"
                        type="number"
                        min="1"
                        step="1"
                        value={servings}
                        onInput={lambda (e: any) { servings = e.target.value; }}
                    />
                </label>
            </div>
        </section>
        <section className="card stack">
            <h2>{f"What it uses ({len(items)})"}</h2>
            {<Empty>No items left. Start over to read the recipe again.</Empty>
                if len(items) == 0
                else None}
            {[
                <div key={keys[i] if i < len(keys) else str(i)} className="draft-item">
                    <div className="row">
                        <label className="field grow">
                            <span>Item</span>
                            <input
                                value={it.name}
                                disabled={it.existing_id != ""}
                                onInput={lambda (e: any) { put(i, item_with(it, name=e.target.value)); }}
                            />
                        </label>
                        <label className="field">
                            <span>{"Servings" if it.kind == "recipe" else "Quantity"}</span>
                            <input
                                className="num"
                                type="number"
                                min="0"
                                step="any"
                                defaultValue={qty(it.quantity)}
                                onInput={lambda (e: any) { put(i, item_with(it, quantity=parseFloat(e.target.value) if e.target.value != "" else 0.0)); }}
                            />
                        </label>
                        <label className="field">
                            <span>Unit</span>
                            {<select
                                value={it.unit}
                                onChange={lambda (e: any) { put(i, item_with(it, unit=e.target.value)); }}
                            >{[<option key={u} value={u}>{u}</option> for u in UNITS]}</select>
                                if it.existing_id == ""
                                else <input className="num" value={it.unit} disabled />}
                        </label>
                        <label className="field grow">
                            <span>Matches</span>
                            <select
                                value={match_value(it)}
                                onChange={lambda (e: any) { rematch(i, e.target.value); }}
                            >
                                <option value="new">New ingredient</option>
                                <optgroup label="In your larder">
                                    {[
                                        <option key={g.id} value={"i:" + g.id}>
                                            {f"{g.name} ({g.unit})"}
                                        </option>
                                        for g in larder
                                    ]}
                                </optgroup>
                                <optgroup label="Your recipes">
                                    {[
                                        <option key={r.id} value={"r:" + r.id}>{r.name}</option>
                                        for r in recipes
                                    ]}
                                </optgroup>
                            </select>
                        </label>
                        <button
                            className="x"
                            type="button"
                            title="Leave this item out"
                            aria-label="Leave this item out"
                            onClick={lambda { drop(i); }}
                        >×</button>
                    </div>
                    {<div className="row">
                        <label className="field">
                            <span>{f"Price per {it.unit}"}</span>
                            <input
                                className="num"
                                type="number"
                                min="0"
                                step="any"
                                defaultValue={str(it.price)}
                                onInput={lambda (e: any) { put(i, item_with(it, price=parseFloat(e.target.value) if e.target.value != "" else 0.0)); }}
                            />
                        </label>
                        <div className="field">
                            <span>Allergens</span>
                            <div className="chips">
                                {[
                                    <label
                                        key={a}
                                        className={"chip check" + (" on" if a in it.allergens else "")}
                                    >
                                        <input
                                            type="checkbox"
                                            checked={a in it.allergens}
                                            onChange={lambda { flip_allergen(i, a); }}
                                        />
                                        {a}
                                    </label>
                                    for a in ALLERGENS
                                ]}
                            </div>
                        </div>
                    </div>
                        if it.existing_id == ""
                        else <div className="chips">
                            <span
                                className={"tag " + ("recipe" if it.kind == "recipe" else "plain")}
                            >{"your recipe" if it.kind == "recipe" else "in your larder"}</span>
                            {[<span key={a} className="tag">{a}</span> for a in it.allergens]}
                        </div>}
                    {<div className="path">{f"From: {it.note}"}</div> if it.note != "" else None}
                </div>
                for (i, it) in enumerate(items)
            ]}
        </section>
        <section className="card stack">
            <label className="field">
                <span>Steps, one per line</span>
                <textarea
                    rows={8}
                    value={steps_text}
                    onInput={lambda (e: any) { steps_text = e.target.value; }}
                />
            </label>
        </section>
        {<div className="error" role="alert">{save_error}</div> if save_error != "" else None}
        <div className="row">
            <button className="btn primary" onClick={save} disabled={saving or len(items) == 0}>
                {"Saving…" if saving else "Save recipe"}
            </button>
            <button className="btn ghost" onClick={start_over} disabled={saving}>Start over</button>
        </div>
    </div>;
}
