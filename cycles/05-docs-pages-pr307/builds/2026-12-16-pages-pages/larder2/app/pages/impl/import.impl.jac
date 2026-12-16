impl page -> JsxPage {
    has text: str = "";
    has reading: bool = False;
    has read_error: str = "";
    has draft: RecipeDraft | None = None;
    has larder: list[IngredientInfo] = [];
    has saving: bool = False;
    has save_error: str = "";
    has rows: list[str] = [];
    has batch: int = 0;

    async can with entry {
        try {
            larder = await list_ingredients();
        } except RemoteError as err {
            larder = [];
        }
    }

    async def read {
        if text.strip() == "" {
            read_error = "Paste a recipe first.";
            return;
        }
        reading = True;
        read_error = "";
        save_error = "";
        try {
            got: ImportResult = await import_recipe(text);
            if got.ok and got.draft is not None {
                draft = got.draft;
                batch = batch + 1;
                rows = [f"{batch}-{k}" for k in range(len(got.draft.items))];
                larder = await list_ingredients();
            } else {
                read_error = got.error;
            }
        } except RemoteError as err {
            read_error = "Couldn't reach the AI: " + err.detail;
        }
        reading = False;
    }

    async def submit(e: any) {
        e.preventDefault();
        await read();
    }

    def with_item(n: int, item: DraftItem) {
        if draft is not None {
            d: RecipeDraft = draft;
            items = [item if k == n else it for (k, it) in enumerate(d.items)];
            draft = RecipeDraft(name=d.name, servings=d.servings, steps=d.steps, items=items);
        }
    }

    def set_head(name: str, servings: int, steps: list[str]) {
        if draft is not None {
            d: RecipeDraft = draft;
            draft = RecipeDraft(name=name, servings=servings, steps=steps, items=d.items);
        }
    }

    def drop_item(n: int) {
        if draft is not None {
            d: RecipeDraft = draft;
            draft = RecipeDraft(
                name=d.name,
                servings=d.servings,
                steps=d.steps,
                items=[it for (k, it) in enumerate(d.items) if k != n],
            );
            rows = [r for (k, r) in enumerate(rows) if k != n];
        }
    }

    def item_copy(
        it: DraftItem,
        name: str,
        qty: float,
        unit: str,
        match_id: str,
        price: float,
        allergens: list[str],
    ) -> DraftItem {
        return DraftItem(
            name=name, qty=qty, unit=unit, match_id=match_id, price=price, allergens=allergens
        );
    }

    def choose_match(n: int, it: DraftItem, value: str) {
        if value == "" {
            with_item(n, item_copy(it, it.name, it.qty, it.unit, "", it.price, it.allergens));
            return;
        }
        for i in larder {
            if i.id == value {
                with_item(
                    n, item_copy(it, i.name, it.qty, i.unit, i.id, i.price, list(i.allergens))
                );
            }
        }
    }

    def flip_allergen(n: int, it: DraftItem, a: str) {
        picked = [x for x in it.allergens if x != a] if a in it.allergens else it.allergens + [a];
        with_item(n, item_copy(it, it.name, it.qty, it.unit, it.match_id, it.price, picked));
    }

    async def save {
        if draft is None {
            return;
        }
        saving = True;
        save_error = "";
        try {
            done: Saved = await save_draft(draft);
            if done.ok {
                navigate("/recipe/" + done.id);
            } else {
                save_error = done.error;
            }
        } except RemoteError as err {
            save_error = "Couldn't save: " + err.detail;
        }
        saving = False;
    }

    def number(raw: str) -> float {
        v = parseFloat(raw);
        return 0.0 if isNaN(v) else v;
    }

    paste_card = <section className="card" aria-labelledby="paste">
        <h2 id="paste">Paste a recipe</h2>
        <p
            className="muted small-text"
        >Plain text from a website, a message or a note. AI picks out the name, servings, ingredients with quantities, and the steps. You check everything before it is saved.</p>
        <form onSubmit={submit}>
            <label htmlFor="paste-text" className="sr-only">Recipe text</label>
            <textarea
                id="paste-text"
                rows={10}
                value={text}
                placeholder="Pancakes (serves 4)\n200 g plain flour\n2 eggs\n300 ml milk\n\n1. Whisk everything together.\n2. Fry in a hot pan."
                onInput={lambda (e: any) { text = e.target.value; }}
            ></textarea>
            <div className="row" style={{"marginTop": "0.6rem"}}>
                <button type="submit" className="primary" disabled={reading}>
                    {"Reading…"
                        if reading
                        else ("Read it again" if draft is not None else "Read with AI")}
                </button>
            </div>
        </form>
        {<Loading text="AI is reading your recipe… this can take up to a minute." />
            if reading
            else None}
        {<ErrorNote text={read_error} on_retry={read} />
            if read_error != "" and not reading
            else None}
    </section>;

    if draft is None {
        return <div>
            <div className="page-head">
                <div><h1>Paste a recipe</h1><p>Turn any recipe text into a saved recipe.</p></div>
            </div>
            {paste_card}
        </div>;
    }
    d: RecipeDraft = draft;
    new_count = len([it for it in d.items if it.match_id == ""]);
    review = <section className="card" aria-labelledby="review">
        <h2 id="review">Check before saving</h2>
        <p className="muted small-text">{len(d.items) - new_count} ingredient{""
                if len(d.items) - new_count == 1
                else "s"} matched your larder; {new_count} will be added as new. Change anything that's wrong.</p>
        <div className="row">
            <div className="field" style={{"flex": "3 1 200px"}}>
                <label htmlFor="d-name">Name</label>
                <input
                    id="d-name"
                    value={d.name}
                    onInput={lambda (e: any) { set_head(e.target.value, d.servings, d.steps); }}
                />
            </div>
            <div className="field">
                <label htmlFor="d-serv">Servings</label>
                <input
                    id="d-serv"
                    type="number"
                    min="1"
                    value={str(d.servings)}
                    onInput={lambda (e: any) { set_head(d.name, max(1, int(number(e.target.value))), d.steps); }}
                />
            </div>
        </div>
        <h3>Ingredients</h3>
        <div className="table-wrap">
            <table>
                <thead>
                    <tr>
                        <th>Ingredient</th>
                        <th>Larder</th>
                        <th className="num">Quantity</th>
                        <th>New ingredient details</th>
                        <th><span className="sr-only">Remove</span></th>
                    </tr>
                </thead>
                <tbody>
                    {[
                        <tr key={rows[n] if n < len(rows) else str(n)}>
                            <td style={{"minWidth": "140px"}}>
                                <label
                                    htmlFor={"i-name-" + str(n)}
                                    className="sr-only"
                                >Ingredient name</label>
                                <input
                                    id={"i-name-" + str(n)}
                                    value={it.name}
                                    disabled={it.match_id != ""}
                                    onInput={lambda (e: any) { with_item(n, item_copy(it, e.target.value, it.qty, it.unit, it.match_id, it.price, it.allergens)); }}
                                />
                            </td>
                            <td style={{"minWidth": "150px"}}>
                                <label
                                    htmlFor={"i-match-" + str(n)}
                                    className="sr-only"
                                >Larder match</label>
                                <select
                                    id={"i-match-" + str(n)}
                                    value={it.match_id}
                                    onChange={lambda (e: any) { choose_match(n, it, e.target.value); }}
                                >
                                    <option value="">New ingredient</option>
                                    {[
                                        <option key={i.id} value={i.id}>{i.name} ({i.unit})</option>
                                        for i in larder
                                    ]}
                                </select>
                            </td>
                            <td className="num" style={{"minWidth": "130px"}}>
                                <div className="row" style={{"flexWrap": "nowrap"}}>
                                    <label
                                        htmlFor={"i-qty-" + str(n)}
                                        className="sr-only"
                                    >Quantity</label>
                                    <input
                                        id={"i-qty-" + str(n)}
                                        inputMode="decimal"
                                        style={{"width": "5.5rem"}}
                                        defaultValue={f"{it.qty:g}"}
                                        onInput={lambda (e: any) { with_item(n, item_copy(it, it.name, number(e.target.value), it.unit, it.match_id, it.price, it.allergens)); }}
                                    />
                                    {<span>{it.unit}</span>
                                        if it.match_id != ""
                                        else <select
                                            aria-label="Unit"
                                            style={{"width": "5.5rem"}}
                                            value={it.unit}
                                            onChange={lambda (e: any) { with_item(n, item_copy(it, it.name, it.qty, e.target.value, it.match_id, it.price, it.allergens)); }}
                                        >
                                            <option value="g">g</option>
                                            <option value="ml">ml</option>
                                            <option value="piece">piece</option>
                                        </select>}
                                </div>
                            </td>
                            <td style={{"minWidth": "220px"}}>
                                {<span className="muted small-text">from your larder</span>
                                    if it.match_id != ""
                                    else <div>
                                        <div
                                            className="row"
                                            style={{"flexWrap": "nowrap", "marginBottom": "0.3rem"}}
                                        >
                                            <label
                                                htmlFor={"i-price-" + str(n)}
                                                className="small-text"
                                                style={{"margin": 0, "whiteSpace": "nowrap"}}
                                            >$ per {it.unit}</label>
                                            <input
                                                id={"i-price-" + str(n)}
                                                inputMode="decimal"
                                                style={{"width": "6rem"}}
                                                defaultValue={f"{it.price:g}"}
                                                onInput={lambda (e: any) { with_item(n, item_copy(it, it.name, it.qty, it.unit, it.match_id, number(e.target.value), it.allergens)); }}
                                            />
                                        </div>
                                        <div className="chips">
                                            {[
                                                <label
                                                    key={a}
                                                    className={"chip on" if a in it.allergens else "chip"}
                                                >
                                                    <input
                                                        type="checkbox"
                                                        checked={a in it.allergens}
                                                        onChange={lambda { flip_allergen(n, it, a); }}
                                                    />
                                                    {a}
                                                </label>
                                                for a in ALL_ALLERGENS
                                            ]}
                                        </div>
                                    </div>}
                            </td>
                            <td>
                                <button
                                    type="button"
                                    className="link danger"
                                    aria-label={"Remove " + it.name}
                                    onClick={lambda { drop_item(n); }}
                                >Remove</button>
                            </td>
                        </tr>
                        for (n, it) in enumerate(d.items)
                    ]}
                </tbody>
            </table>
        </div>
        <div className="field" style={{"marginTop": "1rem"}}>
            <label htmlFor="d-steps">Steps <span className="muted">(one per line)</span></label>
            <textarea
                id="d-steps"
                rows={8}
                value={"\n".join(d.steps)}
                onInput={lambda (e: any) { set_head(d.name, d.servings, e.target.value.split("\n")); }}
            ></textarea>
        </div>
        {<ErrorNote text={save_error} on_retry={save} /> if save_error != "" else None}
        <div className="row">
            <button type="button" className="primary" disabled={saving} onClick={save}>
                {"Saving…" if saving else "Save recipe"}
            </button>
            <button type="button" onClick={lambda { draft = None; }}>Discard draft</button>
        </div>
    </section>;
    return <div>
        <div className="page-head">
            <div>
                <h1>Paste a recipe</h1>
                <p>Review what AI read, then save it to your recipes.</p>
            </div>
        </div>
        {review}
        {paste_card}
    </div>;
}
