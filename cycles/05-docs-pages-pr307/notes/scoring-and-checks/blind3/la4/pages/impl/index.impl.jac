impl AllergenPicker(picked: list[str], onPick: any) -> JsxElement {
    return <fieldset className="allergen-picker">
        <legend>Allergens</legend>
        <div className="chips">
            {[
                <label key={a} className={"chip-toggle on" if a in picked else "chip-toggle"}>
                    <input
                        type="checkbox"
                        checked={a in picked}
                        onChange={lambda (e: any) { onPick(a, e.target.checked); }}
                    />
                    {a}
                </label>
                for a in ALLERGENS
            ]}
        </div>
    </fieldset>;
}

impl IngredientForm(start: IngredientView | None, onSave: any, onCancel: any = None) -> JsxElement {
    has name: str = start.name if start is not None else "";
    has unit: str = start.unit if start is not None else "g";
    has price: str = amount(start.price * bulk(start.unit)) if start is not None else "";
    has allergens: list[str] = start.allergens if start is not None else [];
    has problem: str = "";
    has busy: bool = False;

    def pick(a: str, on: bool) {
        allergens = [x for x in ALLERGENS if (x == a and on) or (x != a and x in allergens)];
    }

    async def submit(e: any) {
        e.preventDefault();
        cost = float(price.strip() or "nan");
        if name.strip() == "" {
            problem = "Give the ingredient a name.";
            return;
        }
        if not (cost >= 0) {
            problem = f"Enter the price per {bulk_label(unit)} as a number, such as 2.50.";
            return;
        }
        busy = True;
        problem = "";
        try {
            await onSave(name, unit, cost / bulk(unit), allergens);
            if start is None {
                name = "";
                price = "";
                allergens = [];
            }
        } except RemoteError as err {
            problem = err.detail;
        }
        busy = False;
    }

    return <form className="ingredient-form" onSubmit={submit}>
        <div className="form-row">
            <label className="field grow">
                <span>Name</span>
                <input
                    value={name}
                    placeholder="e.g. Plain flour"
                    onInput={lambda (e: any) { name = e.target.value; }}
                />
            </label>
            <label className="field">
                <span>Unit</span>
                <select value={unit} onChange={lambda (e: any) { unit = e.target.value; }}>
                    {[<option key={u} value={u}>{u}</option> for u in UNITS]}
                </select>
            </label>
            <label className="field">
                <span>Price per {bulk_label(unit)}</span>
                <input
                    inputMode="decimal"
                    value={price}
                    placeholder="0.00"
                    onInput={lambda (e: any) { price = e.target.value; }}
                />
            </label>
        </div>
        <AllergenPicker picked={allergens} onPick={pick} />
        {<ErrorBox message={problem} /> if problem != "" else None}
        <div className="actions">
            <button type="submit" className="btn btn-primary" disabled={busy}>
                {"Saving…" if busy else ("Save" if start is not None else "Add ingredient")}
            </button>
            {<button type="button" className="btn btn-ghost" onClick={onCancel}>Cancel</button>
                if onCancel is not None
                else None}
        </div>
    </form>;
}

impl page -> JsxPage {
    has items: list[IngredientView] = [];
    has loading: bool = True;
    has problem: str = "";
    has editing: str = "";
    has search: str = "";

    async def load {
        loading = True;
        problem = "";
        try {
            items = await list_ingredients();
        } except RemoteError as err {
            problem = "Couldn't load your larder: " + err.detail;
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    async def add(name: str, unit: str, price: float, allergens: list[str]) {
        await add_ingredient(name, unit, price, allergens);
        items = await list_ingredients();
    }

    async def save(name: str, unit: str, price: float, allergens: list[str]) {
        await update_ingredient(editing, name, unit, price, allergens);
        editing = "";
        items = await list_ingredients();
    }

    async def remove(it: IngredientView) {
        warn = f" It is used in {it.used_in} recipe(s), which will no longer list it."
            if it.used_in > 0
            else "";
        if not window.confirm(f"Remove {it.name} from your larder?{warn}") {
            return;
        }
        try {
            await delete_ingredient(it.id);
            items = await list_ingredients();
        } except RemoteError as err {
            problem = err.detail;
        }
    }

    shown = [it for it in items if search.strip().lower() in it.name.lower()];
    return <section className="page">
        <div className="page-head">
            <div>
                <h1>Your larder</h1>
                <p
                    className="muted"
                >The ingredients your recipes use, with what they cost and the allergens they carry.</p>
            </div>
        </div>
        <div className="card">
            <h2>Add an ingredient</h2>
            <IngredientForm start={None} onSave={add} />
        </div>
        <div className="card">
            <div className="card-head">
                <h2>Ingredients <span className="count">{len(items)}</span></h2>
                <input
                    className="search"
                    type="search"
                    placeholder="Search"
                    aria-label="Search ingredients"
                    value={search}
                    onInput={lambda (e: any) { search = e.target.value; }}
                />
            </div>
            {<Spinner label="Loading your larder…" /> if loading else None}
            {<ErrorBox message={problem} retry={load} /> if problem != "" else None}
            {<p className="empty">Nothing here yet. Add your first ingredient above.</p>
                if not loading and problem == "" and len(items) == 0
                else None}
            {<p className="empty">No ingredient matches “{search}”.</p>
                if len(items) > 0 and len(shown) == 0
                else None}
            <ul className="rows">
                {[
                    <li key={it.id} className="row">
                        {<IngredientForm
                            start={it}
                            onSave={save}
                            onCancel={lambda { editing = ""; }}
                        />
                            if editing == it.id
                            else <div className="row-main">
                                <div className="row-title">
                                    <strong>{it.name}</strong>
                                    <span className="muted">{price_label(
                                            it.price, it.unit
                                        )} · per {it.unit}</span>
                                </div>
                                <div className="chips">
                                    {[
                                        <span key={a} className={"chip allergen-" + a}>{a}</span>
                                        for a in it.allergens
                                    ]}
                                    {<span className="chip chip-quiet">no allergens</span>
                                        if len(it.allergens) == 0
                                        else None}
                                </div>
                                <div className="row-actions">
                                    <button
                                        type="button"
                                        className="btn btn-ghost btn-small"
                                        onClick={lambda { editing = it.id; }}
                                    >Edit</button>
                                    <button
                                        type="button"
                                        className="btn btn-danger-ghost btn-small"
                                        onClick={lambda { remove(it) }}
                                    >Remove</button>
                                </div>
                            </div>}
                    </li>
                    for it in shown
                ]}
            </ul>
        </div>
    </section>;
}
