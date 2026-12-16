impl page -> JsxPage {
    has items: list[IngredientView] = [];
    has loading: bool = True;
    has load_error: str = "";
    has edit_id: str = "";
    has name: str = "";
    has unit: str = "g";
    has price: str = "";
    has picked: list[str] = [];
    has saving: bool = False;
    has form_error: str = "";
    has notice: str = "";
    has filter_text: str = "";

    needle = filter_text.strip().lower();
    shown = [i for i in items if needle == "" or needle in i.name.lower()];

    async def load {
        loading = True;
        load_error = "";
        try {
            items = await list_ingredients();
        } except RemoteError as err {
            load_error = err.detail or "Couldn't load your larder.";
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    def reset {
        edit_id = "";
        name = "";
        unit = "g";
        price = "";
        picked = [];
        form_error = "";
    }

    def start_edit(i: IngredientView) {
        edit_id = i.id;
        name = i.name;
        unit = i.unit;
        price = str(i.price);
        picked = i.allergens;
        form_error = "";
        notice = "";
        window.scrollTo(0, 0);
    }

    def toggle(a: str) {
        picked = [x for x in picked if x != a] if a in picked else picked + [a];
    }

    async def save(e: any) {
        e.preventDefault();
        form_error = "";
        notice = "";
        cost = parseFloat(price);
        if name.strip() == "" {
            form_error = "Give the ingredient a name.";
            return;
        }
        if price.strip() == "" or isNaN(cost) or cost < 0 {
            form_error = "Enter a price of zero or more.";
            return;
        }
        saving = True;
        try {
            done = await save_ingredient(
                IngredientForm(id=edit_id, name=name, unit=unit, price=cost, allergens=picked)
            );
            notice = ("Updated " if edit_id != "" else "Added ") + done.name + ".";
            reset();
            await load();
        } except RemoteError as err {
            form_error = err.detail or "Couldn't save the ingredient.";
        }
        saving = False;
    }

    async def drop(i: IngredientView) {
        if not window.confirm(f"Remove {i.name} from your larder?") {
            return;
        }
        notice = "";
        try {
            items = await delete_ingredient(i.id);
            if edit_id == i.id {
                reset();
            }
            notice = "Removed " + i.name + ".";
        } except RemoteError as err {
            notice = err.detail or "Couldn't remove the ingredient.";
        }
    }

    return <section className="page">
        <div className="page-head">
            <div>
                <h1>Larder</h1>
                <p
                    className="muted"
                >The ingredients your recipes use, with what they cost and the allergens they carry.</p>
            </div>
        </div>
        <div className="split">
            <form className="card stack" onSubmit={save} aria-label="Ingredient">
                <h2>{"Edit ingredient" if edit_id != "" else "Add an ingredient"}</h2>
                <label className="field">
                    <span>Name</span>
                    <input
                        value={name}
                        onChange={lambda (e: any) { name = e.target.value; }}
                        placeholder="e.g. Plain flour"
                    />
                </label>
                <div className="row2">
                    <label className="field">
                        <span>Unit</span>
                        <select value={unit} onChange={lambda (e: any) { unit = e.target.value; }}>
                            {[<option key={u} value={u}>{u}</option> for u in UNITS]}
                        </select>
                    </label>
                    <label className="field">
                        <span>Price per {unit}</span>
                        <input
                            type="number"
                            inputMode="decimal"
                            min="0"
                            step="any"
                            value={price}
                            onChange={lambda (e: any) { price = e.target.value; }}
                            placeholder="0.00"
                        />
                    </label>
                </div>
                <fieldset className="field">
                    <legend>Allergens it contains</legend>
                    <div className="chips">
                        {[
                            <label
                                key={a}
                                className={"chip toggle on" if a in picked else "chip toggle"}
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
                {<div className="state problem" role="alert">
                    <span className="problem-text">{form_error}</span>
                </div>
                    if form_error != ""
                    else None}
                <div className="actions">
                    <button type="submit" className="btn primary" disabled={saving}>
                        {"Saving…"
                            if saving
                            else ("Save changes" if edit_id != "" else "Add to larder")}
                    </button>
                    {<button type="button" className="btn ghost" onClick={reset}>Cancel</button>
                        if edit_id != ""
                        else None}
                </div>
            </form>
            <div className="stack">
                {<p className="notice" role="status">{notice}</p> if notice != "" else None}
                <input
                    className="search"
                    type="search"
                    placeholder="Filter ingredients"
                    aria-label="Filter ingredients"
                    value={filter_text}
                    onChange={lambda (e: any) { filter_text = e.target.value; }}
                />
                {<Loading label="Loading your larder…" /> if loading and len(items) == 0 else None}
                {<Problem message={load_error} retry={load} /> if load_error != "" else None}
                {<Empty>
                    <p>Your larder is empty. Add your first ingredient with the form.</p>
                </Empty>
                    if not loading and load_error == "" and len(items) == 0
                    else None}
                {<ul className="list" aria-label="Ingredients">
                    {[
                        <li key={i.id} className="list-row">
                            <div className="grow">
                                <div className="row-title">{i.name}</div>
                                <div className="muted small">{unit_price(i.price)} per {i.unit}{(
                                        " · "
                                        + money(i.price * 1000)
                                        + " per "
                                        + ("kg" if i.unit == "g" else "l")
                                    )
                                        if i.unit != "piece"
                                        else ""}</div>
                                <div className="chips">
                                    {[
                                        <span key={a} className="chip allergen">{a}</span>
                                        for a in i.allergens
                                    ]}
                                </div>
                                {<div className="muted small">Used in {", ".join(i.used_in)}</div>
                                    if len(i.used_in) > 0
                                    else None}
                            </div>
                            <div className="row-actions">
                                <button
                                    type="button"
                                    className="btn small"
                                    onClick={lambda { start_edit(i); }}
                                >Edit</button>
                                <button
                                    type="button"
                                    className="btn small danger"
                                    onClick={lambda { drop(i) }}
                                >Remove</button>
                            </div>
                        </li>
                        for i in shown
                    ]}
                </ul>
                    if len(shown) > 0
                    else None}
            </div>
        </div>
    </section>;
}
