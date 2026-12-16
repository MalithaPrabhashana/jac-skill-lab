impl page -> JsxPage {
    has items: list[IngredientInfo] = [];
    has loading: bool = True;
    has load_error: str = "";
    has query: str = "";
    has edit_id: str = "";
    has name: str = "";
    has unit: str = "g";
    has price_text: str = "";
    has per_text: str = "1";
    has picked: list[str] = [];
    has busy: bool = False;
    has form_error: str = "";
    has flash: str = "";

    async def load {
        loading = True;
        try {
            items = await list_ingredients();
            load_error = "";
        } except RemoteError as err {
            load_error = error_text(err, "load your larder");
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
        price_text = "";
        per_text = "1";
        picked = [];
        form_error = "";
    }

    def start_edit(i: IngredientInfo) {
        edit_id = i.id;
        name = i.name;
        unit = i.unit;
        small = i.price < 0.05 and i.unit != "piece";
        price_text = amount(i.price * 1000) if small else amount(i.price);
        per_text = "1000" if small else "1";
        picked = i.allergens;
        form_error = "";
        flash = "";
        window.scrollTo({"top": 0, "behavior": "smooth"});
    }

    def toggle(a: str, on: bool) {
        picked = [x for x in picked if x != a] + ([a] if on else []);
    }

    async def submit(e: any) {
        e.preventDefault();
        form_error = "";
        flash = "";
        price = float(price_text) if price_text.strip() != "" else -1.0;
        per = float(per_text) if per_text.strip() != "" else 0.0;
        if price != price or price < 0 {
            form_error = "Enter a price of 0 or more.";
            return;
        }
        if per != per or per <= 0 {
            form_error = "Enter how much that price buys, more than 0.";
            return;
        }
        busy = True;
        try {
            done = await save_ingredient(edit_id, name, unit, price / per, picked);
            if done.ok {
                flash = done.message;
                reset();
                await load();
            } else {
                form_error = done.message;
            }
        } except RemoteError as err {
            form_error = error_text(err, "save the ingredient");
        }
        busy = False;
    }

    async def drop(i: IngredientInfo) {
        if not window.confirm(f"Remove {i.name} from your larder?") {
            return;
        }
        flash = "";
        try {
            done = await delete_ingredient(i.id);
            if done.ok {
                flash = done.message;
                if edit_id == i.id {
                    reset();
                }
                await load();
            } else {
                load_error = done.message;
            }
        } except RemoteError as err {
            load_error = error_text(err, "remove the ingredient");
        }
    }

    needle = query.strip().lower();
    shown = [
        i
        for i in items
        if needle == "" or needle in i.name.lower() or needle in " ".join(i.allergens)
    ];
    per_value = float(per_text) if per_text.strip() != "" else 0.0;
    price_value = float(price_text) if price_text.strip() != "" else 0.0;
    preview = unit_price(price_value / per_value, unit)
        + (" (" + bulk_price(price_value / per_value, unit) + ")" if unit != "piece" else "")
        if per_value > 0 and price_value > 0
        else "";

    return <div>
        <div className="page-head">
            <div>
                <h1>Larder</h1>
                <p>The ingredients your recipes use, what they cost and what's in them.</p>
            </div>
        </div>
        <div className="grid-2">
            <section className="card stack" aria-label="Ingredients">
                <div className="spread">
                    <h2 style={{"margin": "0"}}>{len(items)} ingredient{""
                            if len(items) == 1
                            else "s"}</h2>
                    <input
                        type="search"
                        placeholder="Search by name or allergen"
                        aria-label="Search ingredients"
                        value={query}
                        onInput={lambda (e: any) { query = e.target.value; }}
                        style={{"maxWidth": "260px"}}
                    />
                </div>
                <Notice kind="ok" text={flash} />
                <Notice kind="error" text={load_error} retry={load} />
                {<Loading text="Loading your larder…" />
                    if loading and len(items) == 0
                    else (
                        <div
                            className="empty"
                        >Your larder is empty. Add your first ingredient with the form.</div>
                            if len(items) == 0 and load_error == ""
                            else (<div className="table-wrap">
                                <table>
                                    <thead>
                                        <tr>
                                            <th>Name</th>
                                            <th className="hide-sm">Unit</th>
                                            <th className="num">Price</th>
                                            <th>Allergens</th>
                                            <th><span className="sr-only">Actions</span></th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        {[
                                            <tr key={i.id}>
                                                <td><strong>{i.name}</strong></td>
                                                <td className="hide-sm">{i.unit}</td>
                                                <td className="num">
                                                    {bulk_price(i.price, i.unit)
                                                        if i.price > 0
                                                        else <span
                                                            className="muted"
                                                        >no price yet</span>}
                                                    <div className="small muted">
                                                        {unit_price(i.price, i.unit)
                                                            if i.unit != "piece" and i.price > 0
                                                            else ""}
                                                    </div>
                                                </td>
                                                <td><AllergenChips allergens={i.allergens} /></td>
                                                <td className="num">
                                                    <button
                                                        type="button"
                                                        className="ghost"
                                                        onClick={lambda { start_edit(i); }}
                                                        aria-label={"Edit " + i.name}
                                                    >Edit</button>
                                                    <button
                                                        type="button"
                                                        className="danger"
                                                        onClick={lambda { drop(i) }}
                                                        aria-label={"Remove " + i.name}
                                                    >Remove</button>
                                                </td>
                                            </tr>
                                            for i in shown
                                        ]}
                                    </tbody>
                                </table>
                                {<p className="muted small">Nothing matches “{query}”.</p>
                                    if len(shown) == 0
                                    else None}
                            </div>)
                    )}
            </section>
            <section className="card" aria-label="Ingredient form">
                <form className="stack" onSubmit={submit}>
                    <h2 style={{"margin": "0"}}>
                        {"Edit " + name if edit_id != "" else "Add an ingredient"}
                    </h2>
                    <label>Name
                        <input
                            value={name}
                            placeholder="e.g. Plain flour"
                            onInput={lambda (e: any) { name = e.target.value; }}
                        /></label>
                    <div className="form-grid">
                        <label>Unit
                            <select
                                value={unit}
                                onChange={lambda (e: any) { unit = e.target.value; }}
                            >
                                {[<option key={u} value={u}>{u}</option> for u in UNITS]}
                            </select></label>
                        <label>Price
                            <input
                                type="number"
                                min="0"
                                step="any"
                                inputMode="decimal"
                                placeholder="2.40"
                                value={price_text}
                                onInput={lambda (e: any) { price_text = e.target.value; }}
                            /></label>
                        <label>For how many {unit}<input
                                type="number"
                                min="0"
                                step="any"
                                inputMode="decimal"
                                value={per_text}
                                onInput={lambda (e: any) { per_text = e.target.value; }}
                            /></label>
                    </div>
                    <p className="small muted" style={{"margin": "0"}}>
                        {preview
                            if preview != ""
                            else "Enter what you pay and how much it buys, e.g. 2.40 for 1000 g. "
                                "Larder works out the price per unit."}
                    </p>
                    <fieldset>
                        <legend>Allergens it contains</legend>
                        <div className="checks">
                            {[
                                <label key={a} className="check">
                                    <input
                                        type="checkbox"
                                        checked={a in picked}
                                        onChange={lambda (e: any) { toggle(a, e.target.checked); }}
                                    />
                                    {a}
                                </label>
                                for a in ALLERGENS
                            ]}
                        </div>
                    </fieldset>
                    <Notice kind="error" text={form_error} />
                    <div className="row">
                        <button type="submit" disabled={busy}>
                            {"Saving…"
                                if busy
                                else ("Save changes" if edit_id != "" else "Add ingredient")}
                        </button>
                        {<button type="button" className="secondary" onClick={reset}>Cancel</button>
                            if edit_id != ""
                            else None}
                    </div>
                </form>
            </section>
        </div>
    </div>;
}
