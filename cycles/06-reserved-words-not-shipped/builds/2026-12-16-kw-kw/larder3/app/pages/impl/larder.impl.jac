impl page -> JsxPage {
    has items: list[IngredientInfo] = [];
    has loading: bool = True;
    has load_error: str = "";
    has editing: str = "";
    has name: str = "";
    has unit: str = "g";
    has price: str = "";
    has picked: list[str] = [];
    has error: str = "";
    has notice: str = "";
    has busy: bool = False;
    has query: str = "";

    async def load {
        loading = True;
        load_error = "";
        try {
            items = await list_ingredients();
        } except RemoteError as e {
            load_error = e.detail;
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    def reset {
        editing = "";
        name = "";
        unit = "g";
        price = "";
        picked = [];
        error = "";
    }

    def start_edit(i: IngredientInfo) {
        editing = i.id;
        name = i.name;
        unit = i.unit;
        price = str(i.price);
        picked = i.allergens;
        error = "";
        notice = "";
        window.scrollTo(0, 0);
    }

    def toggle(a: str) {
        if a in picked {
            picked = [x for x in picked if x != a];
        } else {
            picked = picked + [a];
        }
    }

    async def save(e: any) {
        e.preventDefault();
        error = "";
        notice = "";
        cost = 0.0;
        try {
            cost = float(price.strip() or "0");
        } except ValueError {
            error = "The price is a number, such as 0.004.";
            return;
        }
        busy = True;
        try {
            if editing == "" {
                made: IngredientInfo = await add_ingredient(name, unit, cost, picked);
                notice = f"Added {made.name}.";
            } else {
                changed: IngredientInfo = await update_ingredient(
                    editing, name, unit, cost, picked
                );
                notice = f"Saved {changed.name}.";
            }
            reset();
            await load();
        } except RemoteError as err {
            error = err.detail;
        }
        busy = False;
    }

    async def remove(i: IngredientInfo) {
        if not window.confirm(f"Remove {i.name} from your larder?") {
            return;
        }
        error = "";
        notice = "";
        try {
            gone = await delete_ingredient(i.id);
            notice = f"Removed {gone}.";
            if editing == i.id {
                reset();
            }
            await load();
        } except RemoteError as err {
            error = err.detail;
        }
    }

    q = query.strip().lower();
    shown = [i for i in items if q == "" or q in i.name.lower()];
    return <section className="page">
        <div className="page-head">
            <div>
                <h1>Larder</h1>
                <p className="muted">The ingredients your recipes use, with what a unit costs.</p>
            </div>
        </div>
        <div className="split">
            <form
                className="card stack"
                onSubmit={save}
                aria-label={"Edit ingredient" if editing != "" else "Add ingredient"}
            >
                <h2>{"Edit ingredient" if editing != "" else "Add an ingredient"}</h2>
                <label className="field">
                    <span>Name</span>
                    <input
                        name="name"
                        value={name}
                        placeholder="Plain flour"
                        onInput={lambda (e: any) { name = e.target.value; }}
                    />
                </label>
                <div className="row2">
                    <label className="field">
                        <span>Unit</span>
                        <select
                            name="unit"
                            value={unit}
                            onChange={lambda (e: any) { unit = e.target.value; }}
                        >{[<option key={u} value={u}>{u}</option> for u in UNITS]}</select>
                    </label>
                    <label className="field">
                        <span>Price per {unit}</span>
                        <input
                            name="price"
                            inputMode="decimal"
                            value={price}
                            placeholder={"0.002" if unit != "piece" else "0.30"}
                            onInput={lambda (e: any) { price = e.target.value; }}
                        />
                    </label>
                </div>
                <p className="hint">
                    {"Per gram: flour at 2.00 a kilo is 0.002."
                        if unit == "g"
                        else (
                            "Per millilitre: milk at 1.20 a litre is 0.0012."
                                if unit == "ml"
                                else "Per piece: one egg, one lemon."
                        )}
                </p>
                <fieldset className="field">
                    <legend>Allergens it contains</legend>
                    <div className="chips">
                        {[
                            <label
                                key={a}
                                className={"chip-check" + (" on" if a in picked else "")}
                            >
                                <input
                                    type="checkbox"
                                    checked={a in picked}
                                    onChange={lambda { toggle(a); }}
                                />
                                {a}
                            </label>
                            for a in ALLERGENS
                        ]}
                    </div>
                </fieldset>
                {<p className="alert error" role="alert">{error}</p> if error != "" else None}
                <div className="actions">
                    <button className="primary" type="submit" disabled={busy}>
                        {(
                            "Saving…"
                                if busy
                                else ("Save changes" if editing != "" else "Add to larder")
                        )}
                    </button>
                    {<button type="button" className="ghost" onClick={reset}>Cancel</button>
                        if editing != ""
                        else None}
                </div>
            </form>
            <div className="stack">
                {<p className="alert ok" role="status">{notice}</p> if notice != "" else None}
                <input
                    className="search"
                    type="search"
                    aria-label="Find an ingredient"
                    placeholder="Find an ingredient"
                    value={query}
                    onInput={lambda (e: any) { query = e.target.value; }}
                />
                {<p className="muted">Loading your larder…</p>
                    if loading
                    else (
                        <div className="alert error" role="alert">
                            <span>{load_error}</span>
                            <button className="small" onClick={load}>Retry</button>
                        </div>
                            if load_error != ""
                            else (
                                <div className="empty card">
                                    <p><strong>Your larder is empty.</strong></p>
                                    <p
                                        className="muted"
                                    >Add the ingredients you cook with: flour, butter, eggs. Recipes then work out their cost and allergens from them.</p>
                                </div>
                                    if len(items) == 0
                                    else (<ul className="list card">
                                        {[
                                            <li
                                                key={i.id}
                                                className={"item" + (" editing" if i.id == editing else "")}
                                            >
                                                <div className="item-main">
                                                    <span className="item-name">{i.name}</span>
                                                    <span className="muted small">
                                                        {f"{i.price:.4g} per {i.unit}"}
                                                    </span>
                                                </div>
                                                <div className="tags">
                                                    {[
                                                        <span key={a} className={"tag " + a}>
                                                            {a}
                                                        </span>
                                                        for a in i.allergens
                                                    ]}
                                                </div>
                                                <div className="item-actions">
                                                    <button
                                                        className="ghost small"
                                                        onClick={lambda { start_edit(i); }}
                                                    >Edit</button>
                                                    <button
                                                        className="ghost small danger"
                                                        onClick={lambda { remove(i) }}
                                                    >Remove</button>
                                                </div>
                                            </li>
                                            for i in shown
                                        ]}
                                        {<li className="item muted">Nothing matches “{query}”.</li>
                                            if len(shown) == 0
                                            else None}
                                    </ul>)
                            )
                    )}
            </div>
        </div>
    </section>;
}
