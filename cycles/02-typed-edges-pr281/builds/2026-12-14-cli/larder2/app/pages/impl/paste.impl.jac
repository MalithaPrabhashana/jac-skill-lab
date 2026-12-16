impl with_item(items: list[DraftItem], n: int, item: DraftItem) -> list[DraftItem] {
    return [item if i == n else it for (i, it) in enumerate(items)];
}

impl changed(it: DraftItem, field: str, value: any) -> DraftItem {
    return DraftItem(
        name=value if field == "name" else it.name,
        qty=value if field == "qty" else it.qty,
        unit=value if field == "unit" else it.unit,
        existing=value if field == "existing" else it.existing,
        price=value if field == "price" else it.price,
        allergens=value if field == "allergens" else it.allergens,
        note=it.note,
    );
}

impl page -> JsxPage {
    has text: str = "";
    has reading: bool = False;
    has problem: str = "";
    has hint: str = "";
    has draft: Draft | None = None;
    has name: str = "";
    has servings: str = "";
    has steps: str = "";
    has items: list[DraftItem] = [];
    has stock: list[IngredientRow] = [];
    has saving: bool = False;
    has save_problem: str = "";

    async can with entry {
        try {
            have: list[IngredientRow] = await ingredients();
            stock = have;
        } except RemoteError as err {
            stock = [];
        }
    }

    async def read_it {
        if text.strip() == "" {
            hint = "Paste a recipe first.";
            return;
        }
        reading = True;
        problem = "";
        hint = "";
        draft = None;
        try {
            got: Draft = await draft_recipe(text);
            if got.ok {
                draft = got;
                name = got.name;
                servings = str(got.servings);
                steps = "\n".join(got.steps);
                items = got.items;
            } else {
                problem = got.error;
            }
        } except RemoteError as err {
            problem = "Couldn't reach the server: " + err.detail;
        }
        reading = False;
    }

    async def submit(e: any) {
        e.preventDefault();
        await read_it();
    }

    def set_field(n: int, field: str, value: any) {
        items = with_item(items, n, changed(items[n], field, value));
    }

    def pick_match(n: int, chosen: str) {
        it = items[n];
        found = [s for s in stock if s.id == chosen];
        if len(found) > 0 {
            s = found[0];
            items = with_item(
                items,
                n,
                DraftItem(
                    name=s.name,
                    qty=it.qty,
                    unit=s.unit,
                    existing=s.id,
                    price=s.price,
                    allergens=s.allergens,
                    note=it.note,
                ),
            );
        } else {
            items = with_item(items, n, changed(it, "existing", ""));
        }
    }

    def flip_allergen(n: int, a: str) {
        have = items[n].allergens;
        set_field(n, "allergens", [x for x in have if x != a] if a in have else have + [a]);
    }

    def drop_item(n: int) {
        items = [it for (i, it) in enumerate(items) if i != n];
    }

    async def save(e: any) {
        e.preventDefault();
        saving = True;
        save_problem = "";
        count = int(servings) if servings.strip() != "" else 0;
        try {
            out: Outcome = await save_draft(
                Draft(
                    ok=True,
                    error="",
                    name=name,
                    servings=count,
                    steps=steps.split("\n"),
                    items=items,
                ),
            );
            if out.ok {
                navigate("/recipe/" + out.id);
            } else {
                save_problem = out.message;
            }
        } except RemoteError as err {
            save_problem = "Couldn't save: " + err.detail;
        }
        saving = False;
    }

    new_count = len([it for it in items if it.existing == ""]);

    return <>
        <div className="page-head">
            <div>
                <h1>Paste a recipe</h1>
                <p
                    className="sub"
                >AI reads it into ingredients, quantities and steps, matching what is already in your larder. You check it before it is saved.</p>
            </div>
        </div>
        <form className="card stack" onSubmit={submit}>
            <label className="field">Recipe text
                <textarea
                    style={{"minHeight": "14rem"}}
                    value={text}
                    placeholder="Paste a recipe from anywhere: a title, the ingredients and the method."
                    onInput={lambda (e: any) { text = e.target.value; }}
                /></label>
            <div className="row">
                <div className="narrow">
                    <button type="submit" disabled={reading}>
                        {"Reading…"
                            if reading
                            else ("Read it again" if draft is not None else "Read with AI")}
                    </button>
                </div>
                <div className="narrow">
                    <button
                        type="button"
                        className="ghost"
                        disabled={reading}
                        onClick={lambda { text = SAMPLE; }}
                    >Use an example</button>
                </div>
            </div>
            {<Loading text="AI is reading your recipe. This can take up to a minute…" />
                if reading
                else None}
            <Notice text={hint} kind="error" />
            <Retry text={problem} onRetry={read_it} busy={reading} />
        </form>
        {<form className="card stack" onSubmit={save}>
            <div>
                <h2>Check the recipe</h2>
                <p className="muted">
                    {f"{len(items)} ingredients, {len(items) - new_count} from your larder and "
                        f"{new_count} new. Correct anything before saving."}
                </p>
            </div>
            <div className="row">
                <label className="field">Name
                    <input
                        value={name}
                        onInput={lambda (e: any) { name = e.target.value; }}
                    /></label>
                <label className="field narrow">Servings
                    <input
                        type="number"
                        min="1"
                        step="1"
                        value={servings}
                        style={{"width": "110px"}}
                        onInput={lambda (e: any) { servings = e.target.value; }}
                    /></label>
            </div>
            <div className="table-wrap">
                <table>
                    <thead>
                        <tr>
                            <th>Ingredient</th>
                            <th>Quantity</th>
                            <th>In your larder</th>
                            <th>Price per unit and allergens (new only)</th>
                            <th />
                        </tr>
                    </thead>
                    <tbody>
                        {[
                            <tr key={str(n)}>
                                <td style={{"minWidth": "150px"}}>
                                    {<strong>{it.name}</strong>
                                        if it.existing != ""
                                        else <input
                                            value={it.name}
                                            aria-label="Ingredient name"
                                            onInput={lambda (e: any) { set_field(n, "name", e.target.value); }}
                                        />}
                                    {<div className="muted">{it.note}</div>
                                        if it.note != ""
                                        else None}
                                </td>
                                <td style={{"minWidth": "170px"}}>
                                    <div
                                        className="row"
                                        style={{"flexWrap": "nowrap", "gap": "0.4rem"}}
                                    >
                                        <input
                                            type="number"
                                            min="0"
                                            step="any"
                                            defaultValue={amount(it.qty)}
                                            style={{"width": "90px", "flex": "0 0 90px"}}
                                            aria-label={"Quantity of " + it.name}
                                            onInput={lambda (e: any) { set_field(n, "qty", float(e.target.value or "0")); }}
                                        />
                                        {<span
                                            className="muted narrow"
                                            style={{"alignSelf": "center"}}
                                        >{it.unit}</span>
                                            if it.existing != ""
                                            else <select
                                                className="narrow"
                                                value={it.unit}
                                                style={{"width": "80px"}}
                                                aria-label="Unit"
                                                onChange={lambda (e: any) { set_field(n, "unit", e.target.value); }}
                                            >
                                                {[
                                                    <option key={u} value={u}>{u}</option>
                                                    for u in UNITS
                                                ]}
                                            </select>}
                                    </div>
                                </td>
                                <td style={{"minWidth": "160px"}}>
                                    <select
                                        value={it.existing}
                                        aria-label="Match in your larder"
                                        onChange={lambda (e: any) { pick_match(n, e.target.value); }}
                                    >
                                        <option value="">New ingredient</option>
                                        {[
                                            <option key={s.id} value={s.id}>
                                                {f"{s.name} ({s.unit})"}
                                            </option>
                                            for s in stock
                                        ]}
                                    </select>
                                </td>
                                <td>
                                    {<span className="muted">{"Already in your larder"}</span>
                                        if it.existing != ""
                                        else <div className="stack" style={{"gap": "0.4rem"}}>
                                            <input
                                                type="number"
                                                min="0"
                                                step="any"
                                                defaultValue={str(it.price)}
                                                aria-label={"Price per " + it.unit}
                                                style={{"width": "120px"}}
                                                onInput={lambda (e: any) { set_field(n, "price", float(e.target.value or "0")); }}
                                            />
                                            <div className="checks">
                                                {[
                                                    <label
                                                        key={a}
                                                        className={"check on" if a in it.allergens else "check"}
                                                    >
                                                        <input
                                                            type="checkbox"
                                                            checked={a in it.allergens}
                                                            onChange={lambda { flip_allergen(n, a); }}
                                                        />
                                                        {a}
                                                    </label>
                                                    for a in ALLERGENS
                                                ]}
                                            </div>
                                        </div>}
                                </td>
                                <td className="right">
                                    <button
                                        type="button"
                                        className="danger small"
                                        onClick={lambda { drop_item(n); }}
                                    >Remove</button>
                                </td>
                            </tr>
                            for (n, it) in enumerate(items)
                        ]}
                    </tbody>
                </table>
            </div>
            <label className="field">Steps, one per line
                <textarea
                    value={steps}
                    onInput={lambda (e: any) { steps = e.target.value; }}
                /></label>
            <Notice text={save_problem} kind="error" />
            <div className="row">
                <div className="narrow">
                    <button type="submit" disabled={saving}>
                        {"Saving…" if saving else "Save recipe"}
                    </button>
                </div>
                <div className="narrow">
                    <button
                        type="button"
                        className="ghost"
                        onClick={lambda { draft = None; }}
                    >Discard</button>
                </div>
            </div>
        </form>
            if draft is not None
            else None}
    </>;
}
